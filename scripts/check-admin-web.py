"""Exercise the admin website using only temporary managed accounts/content.

Set ADMIN_SMOKE_PASSWORD (and optionally ADMIN_SMOKE_USERNAME). Requires Chrome
and Playwright. Existing users and vocabulary content are never edited.
"""
import json
import os
import secrets
import subprocess
import sys
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
API = 'http://127.0.0.1:3000/api'


def main():
    admin_password = os.environ['ADMIN_SMOKE_PASSWORD']
    suffix = secrets.token_hex(6)
    password = secrets.token_urlsafe(15)
    next_password = secrets.token_urlsafe(15)
    created_users, created_words = [], []

    def api(path, token=None, body=None, method=None, multipart=None, expected=200):
        headers = {'Authorization': 'Bearer ' + token} if token else {}
        payload = json.dumps(body).encode() if body is not None else None
        if payload:
            headers['Content-Type'] = 'application/json'
        if multipart:
            payload, headers['Content-Type'] = multipart
        request = Request(API + path, data=payload, headers=headers, method=method or ('POST' if payload else 'GET'))
        try:
            with urlopen(request, timeout=30) as response:
                assert response.status == expected
                return json.load(response) if response.status != 204 else None
        except HTTPError as error:
            assert error.code == expected, (error.code, error.read().decode())
            return None

    try:
        learner = api('/auth/register', body={'username': 'admin_ui_learner_' + suffix, 'password': password, 'full_name': 'Người học kiểm thử quản trị'}, expected=201)
        created_users.append(learner['user']['id'])
        token = learner['token']
        words = api('/vocabularies', token)[:4]
        for word in words:
            api('/saved-words', token, {'vocabulary_id': word['_id']}, expected=201)
        quiz = api('/quiz/generate', token, {'count': 4})
        answers = []
        for i, question in enumerate(quiz['questions']):
            correct = next(word['word'] for word in words if word['_id'] == question['vocabulary_id'])
            selected = correct if i else next(option for option in question['options'] if option != correct)
            answers.append({'vocabulary_id': question['vocabulary_id'], 'selected': selected, 'response_time_ms': 1000})
        api('/quiz/submit', token, {'answers': answers}, expected=201)
        boundary = 'adminui' + suffix
        image = (ROOT / 'data/test/coco128/coco128/images/train2017/000000000127.jpg').read_bytes()
        payload = f'--{boundary}\r\nContent-Disposition: form-data; name="image"; filename="sample.jpg"\r\nContent-Type: image/jpeg\r\n\r\n'.encode() + image + f'\r\n--{boundary}--\r\n'.encode()
        api('/detection', token, multipart=(payload, f'multipart/form-data; boundary={boundary}'))

        output = ROOT / '.local'
        with sync_playwright() as playwright:
            browser = playwright.chromium.launch(executable_path='C:/Program Files/Google/Chrome/Application/chrome.exe', headless=True)
            page = browser.new_page(viewport={'width': 1440, 'height': 1050})
            page.set_default_timeout(15000)
            errors = []
            page.on('pageerror', lambda error: errors.append(str(error)))
            page.goto('http://localhost:3000/admin/', wait_until='networkidle')
            page.screenshot(path=str(output / 'admin-login.png'))
            page.locator('#username').fill(learner['user']['username'])
            page.locator('#password').fill(password)
            page.locator('#loginButton').click()
            page.locator('#loginError').filter(has_text='không có quyền').wait_for()
            assert not page.locator('#appView').is_visible()
            page.locator('#username').fill(os.environ.get('ADMIN_SMOKE_USERNAME', 'admin'))
            page.locator('#password').fill(admin_password)
            page.locator('#loginButton').click()
            page.locator('#statGrid .stat-card').first.wait_for()
            page.screenshot(path=str(output / 'admin-dashboard.png'))

            page.locator('[data-page="users"]').click()
            page.locator('#addUser').click()
            managed_name = 'admin_ui_managed_' + suffix
            page.locator('#userFullName').fill('Tài khoản kiểm thử quản trị')
            page.locator('#userUsername').fill(managed_name)
            page.locator('#userPassword').fill(password)
            with page.expect_response(lambda response: response.url.endswith('/admin/users') and response.request.method == 'POST') as result:
                page.locator('#saveUserButton').click()
            assert result.value.status == 201
            managed = result.value.json()
            created_users.append(managed['_id'])
            page.locator('#userDialog').wait_for(state='hidden')
            page.locator('#userSearch').fill(managed_name)
            row = page.locator('#userRows tr').filter(has_text=managed_name)
            row.wait_for()
            row.get_by_role('button', name='Sửa tài khoản', exact=True).click()
            page.locator('#userFullName').fill('Tài khoản đã được chỉnh sửa')
            page.locator('#userRole').select_option('admin')
            page.locator('#saveUserButton').click()
            page.locator('#userDialog').wait_for(state='hidden')
            row.get_by_text('Quản trị viên', exact=True).wait_for()
            row.get_by_role('button', name='Khóa tài khoản', exact=True).click()
            page.locator('#confirmButton').click()
            page.locator('#confirmDialog').wait_for(state='hidden')
            row.get_by_text('Đã khóa', exact=True).wait_for()
            api('/auth/login', body={'username': managed_name, 'password': password}, expected=403)
            row.get_by_role('button', name='Mở tài khoản', exact=True).click()
            page.locator('#confirmButton').click()
            page.locator('#confirmDialog').wait_for(state='hidden')
            row.get_by_text('Đang hoạt động', exact=True).wait_for()
            row.get_by_role('button', name='Đặt lại mật khẩu', exact=True).click()
            page.locator('#newPassword').fill(next_password)
            page.locator('#confirmPassword').fill(next_password)
            page.locator('#resetPasswordButton').click()
            page.locator('#passwordDialog').wait_for(state='hidden')
            assert api('/admin/auth/login', body={'username': managed_name, 'password': next_password})['user']['role'] == 'admin'
            row.get_by_role('button', name='Xem tài khoản', exact=True).click()
            page.locator('#detailBody').filter(has_text='Tài khoản đã được chỉnh sửa').wait_for()
            page.locator('#detailDialog [data-close]').first.click()
            page.screenshot(path=str(output / 'admin-users.png'))

            page.locator('[data-page="vocabularies"]').click()
            page.locator('#addVocabulary').click()
            page.locator('#word').fill('browser test')
            page.locator('#label').fill('browser_test_' + suffix)
            page.locator('#meaning').fill('Từ kiểm thử tạm')
            with page.expect_response(lambda response: response.url.endswith('/admin/vocabularies') and response.request.method == 'POST') as result:
                page.locator('#saveVocabularyButton').click()
            assert result.value.status == 201
            word_id = result.value.json()['_id']
            created_words.append(word_id)
            page.locator('#vocabularyDialog').wait_for(state='hidden')
            page.locator('#vocabularySearch').fill('browser_test_' + suffix)
            word_row = page.locator('#vocabularyRows tr').filter(has_text='browser test')
            word_row.get_by_role('button', name='Sửa từ vựng', exact=True).click()
            page.locator('#meaning').fill('Nghĩa đã chỉnh sửa')
            page.locator('#saveVocabularyButton').click()
            page.locator('#vocabularyDialog').wait_for(state='hidden')
            word_row.get_by_text('Nghĩa đã chỉnh sửa', exact=True).wait_for()
            word_row.get_by_role('button', name='Xóa từ vựng', exact=True).click()
            page.locator('#confirmButton').click()
            page.locator('#confirmDialog').wait_for(state='hidden')
            page.locator('#vocabularyRows').filter(has_text='Chưa có dữ liệu').wait_for()

            page.locator('[data-page="quizzes"]').click()
            page.locator('#quizSearch').fill(learner['user']['username'])
            quiz_row = page.locator('#quizRows tr').filter(has_text=learner['user']['username'])
            quiz_row.get_by_role('button', name='Xem đáp án', exact=True).click()
            page.locator('#detailBody').filter(has_text='3/4 câu đúng').wait_for()
            assert page.locator('#detailBody .pill.red').count() == 1
            page.screenshot(path=str(output / 'admin-quiz-detail.png'))
            page.locator('#detailDialog [data-close]').first.click()
            page.locator('[data-page="recognitions"]').click()
            page.locator('#recognitionSearch').fill(learner['user']['username'])
            recognition_row = page.locator('#recognitionRows tr').filter(has_text=learner['user']['username'])
            recognition_row.get_by_role('button', name='Xem nhận diện', exact=True).click()
            page.locator('#detailBody').filter(has_text='Độ tin cậy').wait_for()
            page.locator('#detailDialog [data-close]').first.click()
            page.locator('[data-page="system"]').click()
            page.locator('#systemCards').filter(has_text='Sẵn sàng').wait_for()
            page.screenshot(path=str(output / 'admin-system.png'))
            page.set_viewport_size({'width': 390, 'height': 844})
            page.locator('#menuButton').click()
            page.locator('[data-page="users"]').click()
            page.wait_for_timeout(500)
            page.screenshot(path=str(output / 'admin-mobile.png'))
            assert page.evaluate('document.documentElement.scrollWidth <= innerWidth')
            assert not errors, errors
            browser.close()
        print('PASS: admin website rejects learners; account create/edit/promote/lock/unlock/reset/detail; vocabulary CRUD; quiz answer detail; recognition history; live health; mobile layout. No page errors.')
    finally:
        cleanup = """require('dotenv').config();const mongoose=require('mongoose');
        (async()=>{await mongoose.connect(process.env.MONGODB_URI,{dbName:process.env.MONGODB_DB_NAME||'english_vocabulary'});
        const data=JSON.parse(process.argv[1]);for(const model of ['SavedWord','RecognitionHistory','QuizSession','LearningEvent'])await require('./src/models/'+model).deleteMany({user_id:{$in:data.users}});
        await require('./src/models/User').deleteMany({_id:{$in:data.users}});await require('./src/models/Vocabulary').deleteMany({_id:{$in:data.words}});await mongoose.disconnect();
        })().catch(error=>{console.error(error.message);process.exitCode=1});"""
        subprocess.run(['node', '-e', cleanup, json.dumps({'users': created_users, 'words': created_words})], cwd=ROOT / 'server', check=True)


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    main()

