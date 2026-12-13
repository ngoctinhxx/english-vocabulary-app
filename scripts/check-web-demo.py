"""Check the built web app against local services using an isolated test account.

Serve app/mobile/build/web on localhost:5001 first. Requires Playwright/Chrome.
Saves screenshots to .local; removes only this run's account and records.
"""
import argparse
import json
import secrets
import re
import subprocess
import sys
from pathlib import Path
from urllib.request import Request, urlopen
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
API = 'http://127.0.0.1:3000/api'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--url', default='http://localhost:5001')
    args = parser.parse_args()
    token = None
    user_id = None
    username = 'ui_' + secrets.token_hex(6)
    password = secrets.token_urlsafe(20)

    def api(route, body=None, method=None, multipart=None):
        headers = {'Authorization': 'Bearer ' + token} if token else {}
        if multipart:
            payload, content_type = multipart
            headers['Content-Type'] = content_type
        else:
            payload = json.dumps(body).encode() if body is not None else None
            if payload:
                headers['Content-Type'] = 'application/json'
        with urlopen(Request(API + route, data=payload, headers=headers, method=method or ('POST' if payload else 'GET')), timeout=60) as response:
            return json.load(response)

    try:
        account = api('/auth/register', {'username': username, 'password': password, 'full_name': 'Người học kiểm thử giao diện'})
        user_id, token = account['user']['id'], account['token']
        image = ROOT / 'data/test/coco128/coco128/images/train2017/000000000127.jpg'
        boundary = 'vocalens-' + secrets.token_hex(8)
        payload = (f'--{boundary}\r\nContent-Disposition: form-data; name="image"; filename="sample.jpg"\r\nContent-Type: image/jpeg\r\n\r\n'.encode() + image.read_bytes() + f'\r\n--{boundary}--\r\n'.encode())
        detected = api('/detection', multipart=(payload, f'multipart/form-data; boundary={boundary}'))
        unique = {}
        for item in detected['detections']:
            if item.get('vocabulary'):
                unique[item['vocabulary']['_id']] = item['vocabulary']
        words = list(unique.values())[:4]
        assert len(words) == 4
        for word in words:
            api('/saved-words', {'vocabulary_id': word['_id'], 'image_url': word.get('image_url')})
        saved = api('/saved-words')
        api('/saved-words/' + saved[0]['_id'], {'status': 'mastered'}, method='PATCH')
        answers = {word['_id']: word['word'] for word in words}
        output = ROOT / '.local'
        output.mkdir(exist_ok=True)

        with sync_playwright() as playwright:
            browser = playwright.chromium.launch(executable_path='C:/Program Files/Google/Chrome/Application/chrome.exe', headless=True)
            page = browser.new_page(viewport={'width': 1440, 'height': 1000}, device_scale_factor=1)
            page.set_default_timeout(20000)
            errors = []
            page.on('pageerror', lambda error: errors.append(str(error)))
            page.goto(args.url, wait_until='domcontentloaded')
            page.locator('flt-semantics-placeholder').wait_for(state='attached', timeout=60000)
            page.locator('flt-semantics-placeholder').evaluate('(e) => e.click()')
            page.get_by_role('button', name='Bỏ qua', exact=True).click()
            page.get_by_role('textbox', name='Tên đăng nhập', exact=True).click()
            page.keyboard.type(username, delay=25)
            page.get_by_role('textbox', name='Mật khẩu', exact=True).click()
            page.keyboard.type(password, delay=25)
            page.wait_for_timeout(250)
            with page.expect_response(lambda response: response.url.endswith('/auth/login'), timeout=20000) as login_response:
                page.get_by_role('button', name='Đăng nhập', exact=True).click()
            print('Browser login HTTP:', login_response.value.status, flush=True)
            try:
                page.get_by_role('button', name='Khám phá bằng ảnh', exact=True).wait_for()
            except Exception:
                page.screenshot(path=str(output / 'vocalens-check-error.png'))
                print('Visible UI:', page.locator('body').inner_text(), 'Errors:', errors, flush=True)
                raise
            page.wait_for_timeout(1000)
            page.screenshot(path=str(output / 'vocalens-dashboard.png'))

            page.get_by_text('Thẻ ghi nhớ', exact=True).click()
            page.get_by_role('button', name=re.compile('Lật thẻ xem nghĩa')).click()
            page.wait_for_timeout(600)
            semantics = page.locator('flt-semantics').evaluate_all('(es) => es.map(e => (e.getAttribute("aria-label") || "") + " " + e.innerText).join(" ")')
            assert saved[0]['vocabulary_id']['meaning_vi'] in semantics
            page.screenshot(path=str(output / 'vocalens-flashcards.png'))
            page.get_by_role('button', name='Thẻ tiếp theo', exact=True).click()
            page.wait_for_timeout(600)
            page.get_by_role('button', name='Back', exact=True).click()

            page.get_by_text('Từ vựng của tôi', exact=True).click()
            page.get_by_role('checkbox', name='Đã thuộc (1)', exact=True).click()
            page.wait_for_timeout(400)
            page.screenshot(path=str(output / 'vocalens-collection.png'))
            page.get_by_role('button', name='Back', exact=True).click()

            quiz = []
            page.on('response', lambda response: quiz.extend(response.json()['questions']) if response.url.endswith('/quiz/generate') and response.status == 200 else None)
            page.get_by_role('button', name=re.compile('03.*Ghi nhớ')).click()
            page.wait_for_timeout(1200)
            assert quiz
            for i, question in enumerate(quiz):
                page.get_by_role('button', name=re.compile(r'\b' + re.escape(answers[question['vocabulary_id']]) + r'\b')).last.click()
                page.get_by_role('button', name='Lưu kết quả' if i + 1 == len(quiz) else 'Câu tiếp theo', exact=True).click()
            page.get_by_text('Kết quả ôn tập', exact=True).wait_for()
            page.screenshot(path=str(output / 'vocalens-quiz-result.png'))
            page.get_by_role('button', name='Hoàn thành', exact=True).click()
            page.get_by_text('Tiến độ học tập', exact=True).first.click()
            page.wait_for_timeout(1200)
            assert len(api('/quiz/history')) == 1
            page.screenshot(path=str(output / 'vocalens-progress.png'))
            page.get_by_role('button', name='Back', exact=True).click()
            page.set_viewport_size({'width': 390, 'height': 844})
            page.wait_for_timeout(600)
            page.screenshot(path=str(output / 'vocalens-phone.png'))
            assert not errors, errors
            browser.close()
        print('PASS: browser login, flashcard flip/next, filters, image quiz, saved result, history chart, mobile layout; no page errors.')
    finally:
        if user_id:
            cleanup = """require('dotenv').config();const mongoose=require('mongoose');
            (async()=>{await mongoose.connect(process.env.MONGODB_URI,{dbName:process.env.MONGODB_DB_NAME||'english_vocabulary'});
            const userId=JSON.parse(process.argv[1]);
            for(const model of ['SavedWord','RecognitionHistory','QuizSession','LearningEvent'])await require('./src/models/'+model).deleteMany({user_id:userId});
            await require('./src/models/User').deleteOne({_id:userId});await mongoose.disconnect();
            })().catch(error=>{console.error(error.message);process.exitCode=1});"""
            subprocess.run(['node', '-e', cleanup, json.dumps(user_id)], cwd=ROOT / 'server', check=True)


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    main()

