"""Chrome end-to-end check; only this run's temporary learner is removed."""
import json
import re
import secrets
import subprocess
import sys
from pathlib import Path
from urllib.request import Request, urlopen
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
API = 'http://localhost:3000/api'


def main():
    username, password = 'image_ui_' + secrets.token_hex(6), secrets.token_urlsafe(20)
    user_id, token = None, None

    def api(route, body=None):
        headers = {'Authorization': 'Bearer ' + token} if token else {}
        payload = json.dumps(body).encode() if body is not None else None
        if payload:
            headers['Content-Type'] = 'application/json'
        with urlopen(Request(API + route, data=payload, headers=headers), timeout=30) as response:
            return json.load(response)

    try:
        account = api('/auth/register', {'username': username, 'password': password, 'full_name': 'Kiểm thử ảnh A/B/C'})
        user_id, token = account['user']['id'], account['token']
        assert api('/saved-words') == []  # The shared bank works for a new learner.
        output = ROOT / '.local'
        output.mkdir(exist_ok=True)
        with sync_playwright() as p:
            browser = p.chromium.launch(executable_path='C:/Program Files/Google/Chrome/Application/chrome.exe', headless=True)
            page = browser.new_page(viewport={'width': 1440, 'height': 1050})
            page.set_default_timeout(30000)
            errors = []
            page.on('pageerror', lambda error: errors.append(str(error)))
            page.goto('http://localhost:5000', wait_until='domcontentloaded')
            page.locator('flt-semantics-placeholder').wait_for(state='attached', timeout=60000)
            page.locator('flt-semantics-placeholder').evaluate('(e) => e.click()')
            skip = page.get_by_role('button', name='Bỏ qua', exact=True)
            if skip.count():
                skip.click()
            page.get_by_role('textbox', name='Tên đăng nhập', exact=True).click()
            page.keyboard.type(username, delay=20)
            page.get_by_role('textbox', name='Mật khẩu', exact=True).click()
            page.keyboard.type(password, delay=20)
            page.get_by_role('button', name='Đăng nhập', exact=True).click()
            page.get_by_text('Trắc nghiệm ảnh A/B/C', exact=True).first.click()
            page.get_by_role('button', name='Bóc đề ngẫu nhiên', exact=True).wait_for()
            page.screenshot(path=str(output / 'image-quiz-intro.png'))
            with page.expect_response(lambda r: r.url.endswith('/quiz/random-images/generate')) as response:
                page.get_by_role('button', name='Bóc đề ngẫu nhiên', exact=True).click()
            draft = response.value.json()
            assert draft['question_count'] == 10
            correct = 0
            for i, question in enumerate(draft['questions']):
                assert len(question['options']) == len(set(question['options'])) == 3
                assert 'correct_choice' not in question
                page.get_by_text(question['options'][0], exact=True).wait_for()
                if i == 0:
                    page.screenshot(path=str(output / 'image-quiz-question.png'))
                with page.expect_response(lambda r: r.url.endswith('/answer')) as answer:
                    page.get_by_text(question['options'][0], exact=True).click()
                correct += int(answer.value.json()['is_correct'])
                page.get_by_role('button', name='Lưu kết quả' if i == 9 else 'Câu tiếp theo', exact=True).click()
            page.get_by_text('Hoàn thành bài kiểm tra!', exact=True).wait_for()
            page.get_by_text(f'{correct}/10', exact=True).wait_for()
            history = api('/quiz/history')
            assert len(history) == 1 and history[0]['mode'] == 'random_images'
            assert history[0]['correct_answers'] == correct
            page.screenshot(path=str(output / 'image-quiz-result.png'))
            page.set_viewport_size({'width': 390, 'height': 844})
            page.screenshot(path=str(output / 'image-quiz-phone.png'))
            assert not errors, errors
            print(f'PASS Chrome: new learner, 10 photos, distinct ABC, feedback, score {correct}/10, one saved history, phone layout.')
            browser.close()
    finally:
        if user_id:
            cleanup = """require('dotenv').config();const m=require('mongoose');
            (async()=>{await m.connect(process.env.MONGODB_URI,{dbName:process.env.MONGODB_DB_NAME||'english_vocabulary'});
            const id=JSON.parse(process.argv[1]);for(const name of ['SavedWord','RecognitionHistory','QuizSession','LearningEvent','RandomQuizAttempt'])await require('./src/models/'+name).deleteMany({user_id:id});
            await require('./src/models/User').deleteOne({_id:id});await m.disconnect();})().catch(e=>{console.error(e.message);process.exitCode=1});"""
            subprocess.run(['node', '-e', cleanup, json.dumps(user_id)], cwd=ROOT / 'server', check=True)


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    main()

