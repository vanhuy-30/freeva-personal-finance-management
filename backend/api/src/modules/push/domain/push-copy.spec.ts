import { pushCopy } from './push-copy';

describe('BE-P3-006 daily_log push copy', () => {
  const input = { titleKey: 'daily_log', bodyKey: 'daily_log_body', params: {} };

  it('speaks Vietnamese by default and English for en locales', () => {
    expect(pushCopy('vi', input).title).toBe('Ghi chi hôm nay');
    expect(pushCopy('en-US', input).title).toBe('Log today');
  });
});

describe('BE-P3-007 debt push copy', () => {
  it('names the direction and the days, never the person or amount', () => {
    const due = { titleKey: 'debt_due', bodyKey: 'debt_due_body', params: { direction: 'lent', days: 2, debtId: 'x', dueDate: '2026-11-04' } };
    expect(pushCopy('vi', due)).toEqual({ title: 'Sắp đến hạn thu nợ', body: 'Một khoản cho mượn đến hạn trong 2 ngày.' });
    expect(pushCopy('en', { ...due, params: { ...due.params, direction: 'borrowed', days: 0 } }).body).toBe('A debt you owe is due today.');
    const late = { titleKey: 'debt_overdue', bodyKey: 'debt_overdue_body', params: { direction: 'borrowed', days: 3 } };
    expect(pushCopy('vi', late).title).toBe('Khoản đi mượn quá hạn');
  });
});

describe('budget and bill push copy', () => {
  it('names the budget month, also when it is read later', () => {
    const input = { titleKey: 'budget_threshold', bodyKey: 'budget_threshold_body', params: { threshold: 80, periodFrom: '2026-12-01' } };
    expect(pushCopy('vi', input)).toEqual({ title: 'Ngân sách tháng 12 đã chạm 80%', body: 'Bạn đã dùng đến 80% hạn mức của tháng.' });
    expect(pushCopy('en', input)).toEqual({ title: 'December budget reached 80%', body: "You have used 80% of that month's budget." });
  });

  it('says a bill is due instead of a generic line', () => {
    const due = { titleKey: 'bill_due', bodyKey: 'bill_due_body', params: { ruleId: 'x', dueDate: '2026-12-25', days: 1 } };
    expect(pushCopy('vi', due)).toEqual({ title: 'Hóa đơn sắp đến hạn', body: 'Đến hạn trong 1 ngày.' });
    expect(pushCopy('en', { ...due, params: { ...due.params, days: 0 } }).body).toBe('Due today.');
    const late = { titleKey: 'bill_overdue', bodyKey: 'bill_overdue_body', params: { ruleId: 'x', days: 2 } };
    expect(pushCopy('vi', late)).toEqual({ title: 'Hóa đơn quá hạn', body: 'Đã quá hạn 2 ngày.' });
  });
});
