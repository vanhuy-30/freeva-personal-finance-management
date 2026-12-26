import { EMAIL_LOGO_CID, renderEmail, type EmailContent } from './email-layout';

const content: EmailContent = {
  locale: 'vi',
  heading: 'Xác thực email của bạn',
  paragraphs: ['Cảm ơn bạn đã đăng ký Freeva.'],
  action: { label: 'Xác thực email', url: 'https://freeva.io.vn/verify-email#token=abc&lang=en' },
  notes: ['Link chỉ dùng được một lần.'],
};

describe('renderEmail', () => {
  it('writes the same message as plain text, with the link once', () => {
    const { text } = renderEmail(content);
    expect(text).toBe(
      'Xin chào,\n\n' +
        'Cảm ơn bạn đã đăng ký Freeva.\n\n' +
        'Xác thực email:\nhttps://freeva.io.vn/verify-email#token=abc&lang=en\n\n' +
        'Link chỉ dùng được một lần.\n\n' +
        'Đội ngũ Freeva',
    );
  });

  it('puts the logo, the heading and a button to the link in the HTML', () => {
    const { html, inlineImages } = renderEmail(content);
    expect(html).toContain('<html lang="vi">');
    expect(html).toContain(`src="cid:${EMAIL_LOGO_CID}"`);
    expect(html).toContain('Xác thực email của bạn</h1>');
    expect(html).toContain('href="https://freeva.io.vn/verify-email#token=abc&amp;lang=en"');
    expect(inlineImages).toEqual([expect.objectContaining({ cid: EMAIL_LOGO_CID, contentType: 'image/png' })]);
    expect(inlineImages[0].content.subarray(1, 4).toString()).toBe('PNG');
  });

  it('loads nothing from the network, so opening it tells no server', () => {
    const { html } = renderEmail(content);
    expect(html).not.toMatch(/src="(?!cid:)/);
    expect(html).not.toMatch(/url\(|<link|<script|@import/i);
  });

  it('escapes what it is given', () => {
    const { html } = renderEmail({ ...content, paragraphs: ['<img src=x> "a" & b'] });
    expect(html).toContain('&lt;img src=x&gt; &quot;a&quot; &amp; b');
  });

  it('has no link at all without an action', () => {
    const { html, text } = renderEmail({ ...content, locale: 'en', action: undefined });
    expect(html).not.toContain('<a ');
    expect(text).toMatch(/^Hello,\n/);
    expect(text).toMatch(/The Freeva team$/);
  });
});
