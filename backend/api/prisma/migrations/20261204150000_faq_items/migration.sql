-- WA-P7-E01: FAQ moves from the app, the web support page and the web home page into one list
-- staff edit on web admin. Each item says where it shows; English is optional (falls back to Vietnamese).
CREATE TABLE "FaqItem" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "questionVi" VARCHAR(200) NOT NULL,
  "answerVi" VARCHAR(2000) NOT NULL,
  "questionEn" VARCHAR(200),
  "answerEn" VARCHAR(2000),
  "showInApp" BOOLEAN NOT NULL DEFAULT false,
  "showOnSupport" BOOLEAN NOT NULL DEFAULT false,
  "showOnHome" BOOLEAN NOT NULL DEFAULT false,
  "published" BOOLEAN NOT NULL DEFAULT false,
  "sortOrder" INTEGER NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "FaqItem_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "FaqItem_sortOrder_idx" ON "FaqItem"("sortOrder");

-- Today's texts, word for word, so nothing changes for users until staff edit them.
INSERT INTO "FaqItem" ("questionVi", "answerVi", "questionEn", "answerEn", "showInApp", "showOnSupport", "showOnHome", "sortOrder", "published") 
SELECT v.*, true FROM (VALUES
  ('Ghi một khoản chi thế nào?', 'Chạm nút + ở giữa thanh dưới, nhập số tiền, chọn danh mục rồi lưu. Ví và ngày lấy sẵn lần gần nhất.', 'How do I record an expense?', 'Tap + in the middle of the bottom bar, enter the amount, pick a category and save. Wallet and date reuse your last choice.', true, true, false, 1),
  ('Chuyển tiền giữa hai ví?', 'Chạm nút +, chọn Chuyển, chọn ví đi và ví nhận rồi nhập số tiền. Số dư hai ví cập nhật cùng lúc.', 'Moving money between two wallets?', 'Tap +, choose Transfer, pick the from and to wallets and enter the amount. Both balances update together.', true, true, false, 2),
  ('Xoá nhầm giao dịch thì sao?', 'Chạm Hoàn tác ngay khi vừa xoá. Sau đó vẫn khôi phục được trong Giao dịch, mục Đã xoá.', 'Deleted a transaction by mistake?', 'Tap Undo right after deleting. Later you can still restore it from Deleted in Transactions.', true, true, false, 3),
  ('Tháng tài chính là gì?', 'Là khoảng tính thu chi mỗi tháng. Nếu lương về ngày 5, chọn Tháng tính từ ngày 5 trong Cá nhân để số liệu khớp với bạn.', 'What is a financial month?', 'It''s the period your monthly totals cover. If you''re paid on the 5th, set Month starts on day 5 in Me so the numbers match.', true, true, false, 4),
  ('Khoá app bằng PIN, Face ID', 'Vào Cá nhân, Bảo mật để đặt mã PIN. Có PIN rồi thì bật được Face ID. Không đặt PIN thì app không khoá.', 'Locking the app with PIN or Face ID', 'Go to Me, Security to set a PIN. With a PIN you can turn on Face ID. Without a PIN the app doesn''t lock.', true, true, false, 5),
  ('Dữ liệu của tôi có an toàn?', 'Dữ liệu lưu trong tài khoản Freeva của bạn nên đổi máy không mất. Bạn có thể khoá app bằng PIN để người khác không xem được.', 'Is my data safe?', 'Your data lives in your Freeva account, so changing phones doesn''t lose it. Lock the app with a PIN so others can''t see it.', true, true, false, 6),
  ('Quên mật khẩu?', 'Ở màn Đăng nhập, chạm Quên mật khẩu và nhập email. Mở link trong email trên điện thoại đã cài Freeva để đặt mật khẩu mới.', 'Forgot your password?', 'On the sign-in screen, tap Forgot password and enter your email. Open the link in that email on the phone with Freeva to set a new password.', false, true, false, 7),
  ('Nhập dữ liệu từ app khác?', 'Vào Cá nhân, Nhập từ app khác, chọn tệp CSV. Freeva cho xem trước và hoàn tác được cả lô.', 'Importing from another app?', 'Go to Me, Import from another app, and pick a CSV file. Freeva shows a preview and can undo the whole batch.', false, true, false, 8),
  ('Có cần liên kết tài khoản ngân hàng không?', 'Không. Bạn tự ghi các khoản thu chi, Freeva không đọc dữ liệu ngân hàng của bạn.', 'Do I need to link a bank account?', 'No. You record your own income and spending; Freeva doesn''t read your bank data.', false, false, true, 9),
  ('Đổi điện thoại có mất dữ liệu không?', 'Không. Dữ liệu nằm trong tài khoản Freeva, đăng nhập máy mới là có lại đủ.', 'Will I lose data if I change phones?', 'No. Your data lives in your Freeva account; sign in on the new phone and it''s all there.', false, false, true, 10),
  ('Đang dùng app khác, chuyển qua được không?', 'Được. Xuất tệp CSV từ app cũ rồi nhập vào Freeva, xem trước được và hoàn tác cả lô nếu chưa ưng.', 'Using another app, can I switch?', 'Yes. Export a CSV from your old app and import it into Freeva; preview it and undo the whole batch if it isn''t right.', false, false, true, 11)
) AS v;
