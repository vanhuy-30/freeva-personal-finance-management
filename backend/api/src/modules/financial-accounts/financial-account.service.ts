import { Inject, Injectable } from '@nestjs/common';
import { FINANCIAL_ACCOUNT_REPOSITORY, type FinancialAccountRepository } from './domain/financial-account.repository';
import { minor, validateCredit, type AccountPatch, type FinancialAccount } from './domain/financial-account';
import { FxRateService } from '../fx-rates/fx-rate.service';
import type { AccountQueryDto, CreateAccountDto, ReorderAccountsDto, UpdateAccountDto } from './financial-account.dto';

function response(account: FinancialAccount) {
  return {
    id: account.id, clientId: account.clientId, name: account.name, type: account.type,
    currencyCode: account.currencyCode, initialBalanceMinor: account.initialBalanceMinor.toString(),
    openedOn: account.openedOn.toISOString().slice(0, 10),
    balanceMinor: account.balanceMinor.toString(), sortOrder: account.sortOrder,
    creditLimitMinor: account.creditLimitMinor?.toString() ?? null,
    statementCloseDay: account.statementCloseDay, paymentDueDay: account.paymentDueDay,
    minimumPaymentMinor: account.minimumPaymentMinor?.toString() ?? null,
    statementDueMinor: account.statementDueMinor?.toString() ?? null,
    statementRemainingMinor: account.statementRemainingMinor?.toString() ?? null,
    cardStatement: account.cardStatement
      ? { ...account.cardStatement, remainingMinor: account.cardStatement.remainingMinor.toString() }
      : null,
    archivedAt: account.archivedAt?.toISOString() ?? null, version: account.version,
    createdAt: account.createdAt.toISOString(), updatedAt: account.updatedAt.toISOString(),
    hasTransactions: account.hasTransactions,
  };
}
@Injectable()
export class FinancialAccountService {
  constructor(
    @Inject(FINANCIAL_ACCOUNT_REPOSITORY) private readonly repository: FinancialAccountRepository,
    private readonly rates: FxRateService,
  ) {}

  async create(userId: string, dto: CreateAccountDto) {
    const input = {
      ...dto, clientId: dto.clientId.toLowerCase(), initialBalanceMinor: minor(dto.initialBalanceMinor),
      sortOrder: dto.sortOrder ?? 0,
      creditLimitMinor: dto.creditLimitMinor == null ? null : minor(dto.creditLimitMinor),
      statementCloseDay: dto.statementCloseDay ?? null, paymentDueDay: dto.paymentDueDay ?? null,
      minimumPaymentMinor: dto.minimumPaymentMinor == null ? null : minor(dto.minimumPaymentMinor),
      statementDueMinor: dto.statementDueMinor == null ? null : minor(dto.statementDueMinor),
    };
    validateCredit(input);
    const result = await this.repository.create(userId, input);
    return { account: response(result.account), created: result.created };
  }
  /** Detail adds the balance in the profile currency (BE-P2-013); the stored balance is untouched. */
  async find(userId: string, id: string) {
    const account = await this.repository.find(userId, id);
    const convert = await this.rates.toProfileCurrency(userId);
    return { ...response(account), converted: convert(account.balanceMinor, account.currencyCode) };
  }
  async list(userId: string, query: AccountQueryDto) {
    const result = await this.repository.list(userId, query);
    return { items: result.items.map(response), page: query.page, pageSize: query.pageSize, total: result.total };
  }
  async update(userId: string, id: string, dto: UpdateAccountDto) {
    const { initialBalanceMinor, creditLimitMinor, minimumPaymentMinor, statementDueMinor, ...rest } = dto;
    const patch: AccountPatch = { ...rest };
    if (initialBalanceMinor !== undefined) patch.initialBalanceMinor = minor(initialBalanceMinor);
    if (creditLimitMinor !== undefined) patch.creditLimitMinor = creditLimitMinor === null ? null : minor(creditLimitMinor);
    if (minimumPaymentMinor !== undefined) {
      patch.minimumPaymentMinor = minimumPaymentMinor === null ? null : minor(minimumPaymentMinor);
    }
    if (statementDueMinor !== undefined) {
      patch.statementDueMinor = statementDueMinor === null ? null : minor(statementDueMinor);
    }
    return response(await this.repository.update(userId, id, patch));
  }
  async reorder(userId: string, dto: ReorderAccountsDto) {
    const items = await this.repository.reorder(userId, dto.items.map(item => ({ id: item.id.toLowerCase(), version: item.version })));
    return { items: items.map(response) };
  }
  async archive(userId: string, id: string, version: number): Promise<void> {
    await this.repository.update(userId, id, { version, archived: true });
  }
}
