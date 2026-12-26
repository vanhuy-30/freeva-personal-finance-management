export type AuthLinkKind = 'verify-email' | 'reset-password';

/** Same scheme the mobile app registers; keep in sync with iOS Info.plist and AndroidManifest. */
const APP_SCHEME = 'freeva';

/**
 * Content-Security-Policy for the link pages. Helmet's default would block the inline script, so the
 * page gets its own policy: only this response's nonce may run, and the only network target is the
 * API on the same origin.
 */
export function authLinkCsp(nonce: string): string {
  return [
    "default-src 'none'",
    `script-src 'nonce-${nonce}'`,
    `style-src 'nonce-${nonce}'`,
    "connect-src 'self'",
    "form-action 'none'",
    "base-uri 'none'",
    "frame-ancestors 'none'",
  ].join('; ');
}

const STYLE = `
:root{color-scheme:light dark;--bg1:#eef2fd;--bg2:#fcfdff;--card:#fff;--text:#22283a;--muted:#5c6378;--hint:#7a8196;--accent:#3f67d1;--accent-text:#fff;--blue-bg:#eef2fd;--blue:#3f67d1;--ok-bg:#e9f5f0;--ok:#23795a;--warn-bg:#fbf4e0;--warn:#7a5a00;--shadow:0 1px 2px rgba(34,40,58,.04),0 16px 40px rgba(34,40,58,.08)}
@media (prefers-color-scheme:dark){:root{--bg1:#171c33;--bg2:#12141f;--card:#1b1f33;--text:#eef1f5;--muted:#a7aec4;--hint:#8a91a8;--accent:#6f8ff0;--accent-text:#0b1020;--blue-bg:#232a4d;--blue:#8fa9f5;--ok-bg:#16322a;--ok:#5fcf9f;--warn-bg:#3a3217;--warn:#e6c35c;--shadow:none}}
*{box-sizing:border-box}
body{margin:0;min-height:100vh;display:flex;flex-direction:column;align-items:center;padding:72px 24px 32px;background:linear-gradient(180deg,var(--bg1) 0%,var(--bg2) 46%) no-repeat,var(--bg2);color:var(--text);font:16px/1.5 Inter,-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif}
.brand{display:flex;align-items:center;gap:10px;font-size:22px;font-weight:700;letter-spacing:-.4px}
.mark{width:36px;height:36px;border-radius:12px;background:var(--accent);color:var(--accent-text);display:flex;align-items:center;justify-content:center;font-size:20px}
main{margin:72px 0 0;width:100%;max-width:420px;background:var(--card);border-radius:28px;padding:36px 24px 28px;text-align:center;box-shadow:var(--shadow)}
section{display:flex;flex-direction:column;align-items:center}
section[hidden],p[hidden]{display:none}
.ic{width:72px;height:72px;border-radius:999px;display:flex;align-items:center;justify-content:center;margin-bottom:20px}
.ic svg{width:34px;height:34px}
.ic-blue{background:var(--blue-bg);color:var(--blue)}
.ic-ok{background:var(--ok-bg);color:var(--ok)}
.ic-warn{background:var(--warn-bg);color:var(--warn)}
h1{margin:0;font-size:24px;line-height:30px;font-weight:700;letter-spacing:-.4px}
p{margin:10px 0 0;font-size:15px;line-height:22px;color:var(--muted)}
.hint{margin-top:16px;font-size:13px;line-height:18px;color:var(--hint)}
.btn{display:flex;align-items:center;justify-content:center;width:100%;min-height:52px;margin-top:28px;padding:12px 16px;border:0;border-radius:999px;background:var(--accent);color:var(--accent-text);font:inherit;font-size:16px;font-weight:600;text-decoration:none;cursor:pointer}
.btn[disabled]{opacity:.6;cursor:default}
.foot{margin-top:auto;padding-top:32px;font-size:12px;color:var(--hint)}
`;

const ICON_MAIL = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="3"></rect><path d="M3.5 7l8.5 6 8.5-6"></path></svg>';
const ICON_OK = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"></circle><path d="M8 12l3 3 5-6"></path></svg>';
const ICON_CLOCK = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"></circle><path d="M12 7v5l3 2"></path></svg>';
const ICON_PHONE = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="6" y="2" width="12" height="20" rx="3"></rect><path d="M11 18h2"></path></svg>';

const SCRIPT = `
(function(){
  // A different fragment in the same tab does not reload the page; start over so state matches the link.
  window.addEventListener('hashchange', function(){ location.reload(); });
  var params = new URLSearchParams((location.hash || '').replace(/^#/, ''));
  if (params.get('lang') === 'en') {
    var english = document.getElementById('en');
    document.querySelector('main').replaceChildren(english.content.cloneNode(true));
    document.documentElement.lang = 'en';
    document.title = english.getAttribute('data-title');
    document.querySelector('.foot').textContent = english.getAttribute('data-foot');
  }
  var kind = document.body.getAttribute('data-kind');
  var scheme = document.body.getAttribute('data-scheme');
  var token = params.get('token');
  token = token ? token.toLowerCase() : '';
  var valid = /^[a-f0-9]{64}$/.test(token);
  function show(name){
    var all = document.querySelectorAll('section[data-state]');
    for (var i = 0; i < all.length; i++) {
      all[i].hidden = all[i].getAttribute('data-state') !== name;
    }
  }
  if (!valid) { show('invalid'); return; }

  if (kind === 'reset-password') {
    var open = document.getElementById('open-app');
    open.setAttribute('href', scheme + '://reset-password?token=' + encodeURIComponent(token));
    open.addEventListener('click', function(){
      setTimeout(function(){
        if (!document.hidden) document.getElementById('no-app').hidden = false;
      }, 1800);
    });
    show('idle');
    return;
  }

  var confirmBtn = document.getElementById('confirm');
  var busy = false;
  function verify(){
    if (busy) return;
    busy = true;
    confirmBtn.disabled = true;
    show('busy');
    fetch('/api/v1/auth/verify-email', {
      method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({token: token}),
      cache: 'no-store',
      credentials: 'omit',
      referrerPolicy: 'no-referrer'
    }).then(function(res){
      busy = false;
      confirmBtn.disabled = false;
      if (res.status === 204) show('done');
      else if (res.status === 400) show('expired');
      else if (res.status === 429) show('limited');
      else show('error');
    }).catch(function(){
      busy = false;
      confirmBtn.disabled = false;
      show('error');
    });
  }
  confirmBtn.addEventListener('click', verify);
  var retries = document.querySelectorAll('[data-retry]');
  for (var j = 0; j < retries.length; j++) retries[j].addEventListener('click', verify);
  show('idle');
})();
`;

const VERIFY_SECTIONS = `
<section data-state="idle" hidden>
  <div class="ic ic-blue">${ICON_MAIL}</div>
  <h1>Xác thực email</h1>
  <p>Bấm nút bên dưới để xác thực email cho tài khoản Freeva của bạn.</p>
  <button id="confirm" class="btn" type="button">Xác thực email</button>
  <span class="hint">Link chỉ dùng được một lần.</span>
</section>
<section data-state="busy" hidden>
  <div class="ic ic-blue">${ICON_MAIL}</div>
  <h1>Đang xác thực…</h1>
  <p>Vui lòng chờ trong giây lát.</p>
</section>
<section data-state="done" hidden>
  <div class="ic ic-ok">${ICON_OK}</div>
  <h1>Email đã được xác nhận</h1>
  <p>Bạn có thể quay lại ứng dụng Freeva và tiếp tục.</p>
</section>
<section data-state="expired" hidden>
  <div class="ic ic-warn">${ICON_CLOCK}</div>
  <h1>Link đã hết hạn hoặc đã dùng</h1>
  <p>Mở ứng dụng Freeva và chọn gửi lại email xác nhận để nhận link mới.</p>
</section>
<section data-state="limited" hidden>
  <div class="ic ic-warn">${ICON_CLOCK}</div>
  <h1>Thử quá nhiều lần</h1>
  <p>Hãy chờ vài phút rồi thử lại.</p>
  <button class="btn" type="button" data-retry>Thử lại</button>
</section>
<section data-state="error" hidden>
  <div class="ic ic-warn">${ICON_CLOCK}</div>
  <h1>Chưa xác thực được</h1>
  <p>Có lỗi kết nối hoặc máy chủ. Hãy thử lại sau ít phút.</p>
  <button class="btn" type="button" data-retry>Thử lại</button>
</section>`;

const RESET_SECTIONS = `
<section data-state="idle" hidden>
  <div class="ic ic-blue">${ICON_PHONE}</div>
  <h1>Đặt lại mật khẩu</h1>
  <p>Mở ứng dụng Freeva trên điện thoại này để đặt mật khẩu mới.</p>
  <a id="open-app" class="btn" href="#">Mở Freeva</a>
  <p id="no-app" class="hint" hidden>Chưa mở được? Hãy cài ứng dụng Freeva, hoặc mở lại link trong email trên điện thoại đã cài.</p>
</section>`;

const INVALID_SECTION = `
<section data-state="invalid" hidden>
  <div class="ic ic-warn">${ICON_CLOCK}</div>
  <h1>Link không hợp lệ</h1>
  <p>Link bị thiếu hoặc không đúng. Hãy mở lại link trong email, hoặc yêu cầu gửi email mới trong ứng dụng Freeva.</p>
</section>`;

const VERIFY_SECTIONS_EN = `
<section data-state="idle" hidden>
  <div class="ic ic-blue">${ICON_MAIL}</div>
  <h1>Verify your email</h1>
  <p>Tap the button below to verify the email address of your Freeva account.</p>
  <button id="confirm" class="btn" type="button">Verify email</button>
  <span class="hint">The link can be used only once.</span>
</section>
<section data-state="busy" hidden>
  <div class="ic ic-blue">${ICON_MAIL}</div>
  <h1>Verifying…</h1>
  <p>This takes a moment.</p>
</section>
<section data-state="done" hidden>
  <div class="ic ic-ok">${ICON_OK}</div>
  <h1>Email verified</h1>
  <p>You can go back to the Freeva app and carry on.</p>
</section>
<section data-state="expired" hidden>
  <div class="ic ic-warn">${ICON_CLOCK}</div>
  <h1>This link has expired or was already used</h1>
  <p>Open the Freeva app and choose to resend the verification email to get a new link.</p>
</section>
<section data-state="limited" hidden>
  <div class="ic ic-warn">${ICON_CLOCK}</div>
  <h1>Too many attempts</h1>
  <p>Wait a few minutes, then try again.</p>
  <button class="btn" type="button" data-retry>Try again</button>
</section>
<section data-state="error" hidden>
  <div class="ic ic-warn">${ICON_CLOCK}</div>
  <h1>Not verified yet</h1>
  <p>Something went wrong with the connection or the server. Try again in a few minutes.</p>
  <button class="btn" type="button" data-retry>Try again</button>
</section>`;

const RESET_SECTIONS_EN = `
<section data-state="idle" hidden>
  <div class="ic ic-blue">${ICON_PHONE}</div>
  <h1>Reset your password</h1>
  <p>Open the Freeva app on this phone to set a new password.</p>
  <a id="open-app" class="btn" href="#">Open Freeva</a>
  <p id="no-app" class="hint" hidden>Didn't open? Install the Freeva app, or open the link in the email on a phone that has it.</p>
</section>`;

const INVALID_SECTION_EN = `
<section data-state="invalid" hidden>
  <div class="ic ic-warn">${ICON_CLOCK}</div>
  <h1>This link is not valid</h1>
  <p>The link is incomplete or wrong. Open the link in the email again, or ask for a new email in the Freeva app.</p>
</section>`;

/**
 * Static HTML for the email link pages. No value from the request ever reaches the markup: the
 * token lives in the URL fragment and is read only by the script in the browser. The English copy
 * waits in a template because the script alone knows the link's language.
 */
export function renderAuthLinkPage(kind: AuthLinkKind, nonce: string): string {
  const title = kind === 'verify-email' ? 'Xác thực email' : 'Đặt lại mật khẩu';
  const sections = kind === 'verify-email' ? VERIFY_SECTIONS : RESET_SECTIONS;
  const titleEn = kind === 'verify-email' ? 'Verify your email' : 'Reset your password';
  const sectionsEn = kind === 'verify-email' ? VERIFY_SECTIONS_EN : RESET_SECTIONS_EN;
  return `<!doctype html>
<html lang="vi">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex, nofollow">
<meta name="referrer" content="no-referrer">
<title>${title} · Freeva</title>
<style nonce="${nonce}">${STYLE}</style>
</head>
<body data-kind="${kind}" data-scheme="${APP_SCHEME}">
<span class="brand"><span class="mark">F</span>Freeva</span>
<main>
${sections}
${INVALID_SECTION}
<noscript><h1>Cần bật JavaScript</h1><p>Hãy bật JavaScript trong trình duyệt rồi mở lại link.</p></noscript>
</main>
<template id="en" data-title="${titleEn} · Freeva" data-foot="Freeva · Personal finance">${sectionsEn}
${INVALID_SECTION_EN}
</template>
<span class="foot">Freeva · Quản lý tài chính cá nhân</span>
<script nonce="${nonce}">${SCRIPT}</script>
</body>
</html>
`;
}
