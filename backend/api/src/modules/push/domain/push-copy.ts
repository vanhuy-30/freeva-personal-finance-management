export type PushLocale = 'vi' | 'en';

export type PushCopyInput = {
  titleKey: string;
  bodyKey: string;
  params: Record<string, string | number>;
};

type Copy = { title: string; body: string };

const GENERIC: Record<PushLocale, Copy> = {
  vi: { title: 'Freeva', body: 'Bạn có thông báo mới.' },
  en: { title: 'Freeva', body: 'You have a new notification.' },
};

function param(params: Record<string, string | number>, key: string): string {
  return String(params[key] ?? '');
}

/** Month of `periodFrom` (YYYY-MM-DD): "12" or "December". */
function monthName(params: Record<string, string | number>, lang: PushLocale): string {
  const month = Number(param(params, 'periodFrom').slice(5, 7));
  return lang === 'vi' ? String(month) : new Intl.DateTimeFormat('en-US', { month: 'long', timeZone: 'UTC' }).format(Date.UTC(2026, month - 1, 1));
}

/** Same wording as the in-app inbox (apps/mobile app_*.arb notifyInbox*). Only non-sensitive params are used. */
export function pushCopy(locale: string, input: PushCopyInput): Copy {
  const lang: PushLocale = locale.toLowerCase().startsWith('en') ? 'en' : 'vi';
  const { titleKey, params } = input;
  const days = Number(params.days ?? 0);
  switch (titleKey) {
    case 'budget_threshold':
      return lang === 'vi'
        ? { title: `Ngân sách tháng ${monthName(params, lang)} đã chạm ${param(params, 'threshold')}%`, body: `Bạn đã dùng đến ${param(params, 'threshold')}% hạn mức của tháng.` }
        : { title: `${monthName(params, lang)} budget reached ${param(params, 'threshold')}%`, body: `You have used ${param(params, 'threshold')}% of that month's budget.` };
    case 'bill_due': {
      const when = days <= 0 ? 'hôm nay' : `trong ${days} ngày`;
      const whenEn = days <= 0 ? 'today' : `in ${days} day${days === 1 ? '' : 's'}`;
      return lang === 'vi' ? { title: 'Hóa đơn sắp đến hạn', body: `Đến hạn ${when}.` } : { title: 'Bill due soon', body: `Due ${whenEn}.` };
    }
    case 'bill_overdue':
      return lang === 'vi'
        ? { title: 'Hóa đơn quá hạn', body: `Đã quá hạn ${days} ngày.` }
        : { title: 'Bill overdue', body: `${days} day${days === 1 ? '' : 's'} overdue.` };
    case 'recurring_soon':
      return lang === 'vi'
        ? { title: 'Định kỳ sắp chạy', body: `Một giao dịch định kỳ chạy vào ${param(params, 'executionDate')}.` }
        : { title: 'Recurring about to run', body: `A recurring transaction runs on ${param(params, 'executionDate')}.` };
    case 'card_due': {
      const vi = days <= 0 ? 'Thẻ đến hạn hôm nay.' : `Thẻ đến hạn trong ${days} ngày.`;
      const en = days <= 0 ? 'A card is due today.' : `A card is due in ${days} day${days === 1 ? '' : 's'}.`;
      return lang === 'vi' ? { title: 'Thẻ sắp đến hạn', body: vi } : { title: 'Card due soon', body: en };
    }
    case 'card_high_debt':
      return lang === 'vi'
        ? { title: 'Dư nợ thẻ cao', body: `Bạn đã dùng ${param(params, 'threshold')}% hạn mức thẻ.` }
        : { title: 'High card balance', body: `You have used ${param(params, 'threshold')}% of a card limit.` };
    case 'card_near_limit':
      return lang === 'vi'
        ? { title: 'Thẻ sắp vượt hạn mức', body: `Bạn đã dùng ${param(params, 'threshold')}% hạn mức thẻ.` }
        : { title: 'Card near its limit', body: `You have used ${param(params, 'threshold')}% of a card limit.` };
    case 'debt_due': {
      const lent = params.direction === 'lent';
      const when = days <= 0 ? 'hôm nay' : `trong ${days} ngày`;
      const whenEn = days <= 0 ? 'today' : `in ${days} day${days === 1 ? '' : 's'}`;
      return lang === 'vi'
        ? { title: lent ? 'Sắp đến hạn thu nợ' : 'Sắp đến hạn trả nợ', body: `Một khoản ${lent ? 'cho mượn' : 'đi mượn'} đến hạn ${when}.` }
        : { title: lent ? 'Money owed to you is due' : 'A debt is due soon', body: `A ${lent ? 'loan you made' : 'debt you owe'} is due ${whenEn}.` };
    }
    case 'debt_overdue': {
      const lent = params.direction === 'lent';
      return lang === 'vi'
        ? { title: lent ? 'Khoản cho mượn quá hạn' : 'Khoản đi mượn quá hạn', body: `Đã quá hạn ${days} ngày.` }
        : { title: lent ? 'Money owed to you is overdue' : 'A debt is overdue', body: `It is ${days} day${days === 1 ? '' : 's'} overdue.` };
    }
    case 'daily_log':
      return lang === 'vi'
        ? { title: 'Ghi chi hôm nay', body: 'Hôm nay bạn chưa ghi giao dịch nào. Ghi nhanh trước khi quên nhé.' }
        : { title: 'Log today', body: "You haven't logged anything today. Add it before you forget." };
    default:
      return GENERIC[lang];
  }
}
