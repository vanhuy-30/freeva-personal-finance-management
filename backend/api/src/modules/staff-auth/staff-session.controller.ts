import {
  Body,
  Controller,
  Delete,
  Get,
  Header,
  HttpCode,
  Post,
  Req,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import { AuthExceptionFilter } from '../auth/auth-exception.filter';
import { AuthRateLimitGuard } from '../auth/auth-rate-limit.guard';
import { StaffAuthGuard } from './staff-auth.guard';
import type { StaffRequest } from './staff-principal';
import { StaffSignInDto } from './staff-session.dto';
import { StaffSessionService } from './staff-session.service';

/**
 * BE-P7-E03: web admin sign-in with email and password.
 * AuthRateLimitGuard blocks guessing: 30 attempts per source IP and 5 per email in 15 minutes
 * (keyed by the handler name, so it does not share counters with app sign-in).
 */
@Controller('admin/sessions')
@UseFilters(AuthExceptionFilter)
export class StaffSessionController {
  constructor(private readonly sessions: StaffSessionService) {}

  @Post()
  @HttpCode(201)
  @Header('Cache-Control', 'no-store')
  @UseGuards(AuthRateLimitGuard)
  staffSignIn(@Body() body: StaffSignInDto) {
    return this.sessions.signIn(body.email, body.password);
  }

  /** Who is signed in, for the admin sidebar. */
  @Get('current')
  @Header('Cache-Control', 'no-store')
  @UseGuards(StaffAuthGuard)
  current(@Req() request: StaffRequest) {
    return this.sessions.current(request.staff.sessionId);
  }

  @Delete('current')
  @HttpCode(204)
  @UseGuards(StaffAuthGuard)
  async signOut(@Req() request: StaffRequest): Promise<void> {
    await this.sessions.signOut(request.staff.id, request.staff.sessionId);
  }
}
