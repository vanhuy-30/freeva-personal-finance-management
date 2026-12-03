import {
  Controller,
  Header,
  HttpCode,
  Post,
  Req,
  UnauthorizedException,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import type { Request } from 'express';
import { AuthExceptionFilter } from '../auth/auth-exception.filter';
import { AuthRateLimitGuard } from '../auth/auth-rate-limit.guard';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { StaffAuthGuard } from './staff-auth.guard';

/**
 * WA-P2-105: the admin's sign-in step. It checks the staff token like every admin call, and
 * also writes `staff.sign_in` to the audit log, success or failure, so the login screen's
 * promise ("mỗi lần đăng nhập… được ghi nhật ký") holds. Rate limited per source IP, which also
 * caps guessing the token. The token itself is never stored or logged.
 */
@Controller('admin/sessions')
@UseFilters(AuthExceptionFilter)
@UseGuards(AuthRateLimitGuard)
export class StaffSessionController {
  constructor(
    private readonly staffAuth: StaffAuthGuard,
    private readonly prisma: PrismaService,
  ) {}

  @Post()
  @HttpCode(204)
  @Header('Cache-Control', 'no-store')
  async signIn(@Req() request: Request): Promise<void> {
    let staffId: string;
    try {
      staffId = this.staffAuth.authenticate(request).id;
    } catch (error) {
      if (error instanceof UnauthorizedException) await this.record(null, 'failure');
      throw error;
    }
    await this.record(staffId, 'success');
  }

  /** A failed attempt has no known actor, so it is recorded as `system` (the audit table requires it). */
  private async record(staffId: string | null, outcome: 'success' | 'failure') {
    await this.prisma.auditEvent.create({
      data: {
        actorType: staffId ? 'staff' : 'system',
        actorId: staffId,
        action: 'staff.sign_in',
        targetType: 'staff',
        targetId: staffId,
        outcome,
      },
    });
  }
}
