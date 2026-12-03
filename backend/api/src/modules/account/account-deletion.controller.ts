import { Body, Controller, Header, HttpCode, Post, UseFilters, UseGuards } from '@nestjs/common';
import { AuthExceptionFilter } from '../auth/auth-exception.filter';
import { AuthRateLimitGuard } from '../auth/auth-rate-limit.guard';
import { AuthService } from '../auth/auth.service';
import { EmailDto, TokenDto } from '../auth/dto/auth.dto';
import { AuthCrypto } from '../auth/infrastructure/auth-crypto';
import { AccountService } from './account.service';

/**
 * BE-P2-102: delete an account from the web without the app (store requirement). The request
 * always answers 202 so it never tells whether an email has an account; the emailed link carries a
 * single-use token in its fragment, which the web page sends here on an explicit tap.
 */
@Controller('v1/account/deletion-requests')
@UseFilters(AuthExceptionFilter)
@UseGuards(AuthRateLimitGuard)
export class AccountDeletionController {
  constructor(
    private readonly accounts: AccountService,
    private readonly auth: AuthService,
    private readonly crypto: AuthCrypto,
  ) {}

  @Post()
  @HttpCode(202)
  @Header('Cache-Control', 'no-store')
  requestDeletion(@Body() body: EmailDto) {
    return this.auth.requestEmail(body.email, 'delete_account');
  }

  @Post('check')
  @HttpCode(200)
  @Header('Cache-Control', 'no-store')
  checkDeletion(@Body() body: TokenDto) {
    return this.accounts.deletionEmail(this.crypto.digest(body.token));
  }

  @Post('confirm')
  @HttpCode(204)
  @Header('Cache-Control', 'no-store')
  async confirmDeletion(@Body() body: TokenDto): Promise<void> {
    await this.accounts.removeByToken(this.crypto.digest(body.token));
  }
}
