import { Controller, Delete, Get, Header, Param, ParseUUIDPipe, Put, Query, Req, UseGuards } from '@nestjs/common';
import { StaffAuthGuard } from '../staff-auth/staff-auth.guard';
import type { StaffRequest } from '../staff-auth/staff-principal';
import { FeedbackQueryDto } from './admin-feedback.dto';
import { AdminFeedbackRepository } from './admin-feedback.repository';

/** WA-P7-E01: Góp ý on web admin. */
@Controller('admin/feedback')
@UseGuards(StaffAuthGuard)
export class AdminFeedbackController {
  constructor(private readonly feedback: AdminFeedbackRepository) {}

  @Get()
  @Header('Cache-Control', 'no-store')
  list(@Query() query: FeedbackQueryDto) {
    return this.feedback.list(query);
  }

  @Get(':id')
  @Header('Cache-Control', 'no-store')
  detail(@Req() request: StaffRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.feedback.detail(request.staff.id, id);
  }

  @Put(':id/handled')
  @Header('Cache-Control', 'no-store')
  handle(@Req() request: StaffRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.feedback.setHandled(request.staff.id, id, true);
  }

  @Delete(':id/handled')
  @Header('Cache-Control', 'no-store')
  reopen(@Req() request: StaffRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.feedback.setHandled(request.staff.id, id, false);
  }
}
