import type { InlineImage } from './email-sender';
import { EMAIL_LOGO_PNG_BASE64 } from './email-logo';

export const EMAIL_LOGO_CID = 'freeva-logo';

/** One message, written once and sent both as HTML and as plain text. */
export interface EmailContent {
  locale: 'vi' | 'en';
  heading: string;
  paragraphs: string[];
  /** The one thing to tap. */
  action?: { label: string; url: string; danger?: boolean };
  /** Small print under the button. */
  notes: string[];
}

export interface RenderedEmail {
  text: string;
  html: string;
  inlineImages: InlineImage[];
}

const WORDS = {
  vi: {
    greeting: 'Xin chào,',
    team: 'Đội ngũ Freeva',
    footer: 'Freeva · Quản lý tài chính cá nhân',
    fallback: 'Nút không bấm được? Sao chép link này vào trình duyệt:',
  },
  en: {
    greeting: 'Hello,',
    team: 'The Freeva team',
    footer: 'Freeva · Personal finance',
    fallback: 'Button not working? Copy this link into your browser:',
  },
};

// Brand colours from packages/design-tokens (light); mail clients take only inline values.
const INK = '#22283a';
const BODY = '#5c6378';
const HINT = '#6b7288';
const PRIMARY = '#3f67d1';
const DANGER = '#b83434';
const PAGE = '#f4f6fb';
const LINE = '#e4e7f0';
const FONT = "-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif";

const escape = (value: string) =>
  value.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

const paragraph = (value: string, style: string) => `<p style="margin:0 0 12px;${style}">${escape(value)}</p>`;

function button(action: NonNullable<EmailContent['action']>): string {
  const colour = action.danger ? DANGER : PRIMARY;
  return (
    `<table role="presentation" cellpadding="0" cellspacing="0" style="margin:24px auto"><tr>` +
    `<td bgcolor="${colour}" style="border-radius:999px">` +
    `<a href="${escape(action.url)}" style="display:inline-block;padding:14px 32px;font-size:16px;font-weight:600;color:#ffffff;text-decoration:none;border-radius:999px">${escape(action.label)}</a>` +
    `</td></tr></table>`
  );
}

function fallback(url: string, label: string): string {
  return (
    `<div style="margin-top:24px;padding-top:20px;border-top:1px solid ${LINE}">` +
    paragraph(label, `font-size:12px;line-height:18px;color:${HINT}`) +
    `<p style="margin:0;font-size:12px;line-height:18px;word-break:break-all"><a href="${escape(url)}" style="color:${PRIMARY}">${escape(url)}</a></p></div>`
  );
}

export function renderEmail(content: EmailContent): RenderedEmail {
  const words = WORDS[content.locale];
  const { heading, paragraphs, action, notes } = content;
  const text = [
    words.greeting,
    ...paragraphs,
    ...(action ? [`${action.label}:\n${action.url}`] : []),
    ...notes,
    words.team,
  ].join('\n\n');

  const html = `<!doctype html>
<html lang="${content.locale}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light">
<meta name="supported-color-schemes" content="light">
<title>${escape(heading)}</title>
</head>
<body style="margin:0;padding:0;background:${PAGE};font-family:${FONT};color:${INK}">
<div style="display:none;max-height:0;overflow:hidden">${escape(paragraphs[0] ?? heading)}</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" bgcolor="${PAGE}"><tr><td align="center" style="padding:32px 16px">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:480px"><tr><td bgcolor="#ffffff" style="border-radius:20px;padding:32px 28px">
<div style="text-align:center;margin-bottom:28px"><img src="cid:${EMAIL_LOGO_CID}" width="140" height="40" alt="Freeva" style="border:0"></div>
<h1 style="margin:0 0 20px;font-size:22px;line-height:30px;font-weight:700;text-align:center;color:${INK}">${escape(heading)}</h1>
${[words.greeting, ...paragraphs].map((line) => paragraph(line, `font-size:15px;line-height:23px;color:${BODY}`)).join('\n')}
${action ? button(action) : ''}
${notes.map((note) => paragraph(note, `font-size:13px;line-height:20px;color:${HINT}`)).join('\n')}
<p style="margin:20px 0 0;font-size:15px;line-height:23px;color:${INK}">${escape(words.team)}</p>
${action ? fallback(action.url, words.fallback) : ''}
</td></tr></table>
<p style="margin:16px 0 0;font-size:12px;color:${HINT}">${escape(words.footer)}</p>
</td></tr></table>
</body>
</html>
`;

  const logo = {
    cid: EMAIL_LOGO_CID,
    filename: 'freeva.png',
    contentType: 'image/png',
    content: Buffer.from(EMAIL_LOGO_PNG_BASE64, 'base64'),
  };
  return { text, html, inlineImages: [logo] };
}
