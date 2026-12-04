import { Controller, Get, Header, Query, UseGuards } from '@nestjs/common';
import { StaffAuthGuard } from '../staff-auth/staff-auth.guard';
import { OverviewQueryDto } from './admin-overview.dto';
import { AdminOverviewRepository } from './admin-overview.repository';

/** WA-P7-E01: Tổng quan on web admin. */
@Controller('admin/overview')
@UseGuards(StaffAuthGuard)
export class AdminOverviewController {
  constructor(private readonly overview: AdminOverviewRepository) {}

  @Get()
  @Header('Cache-Control', 'no-store')
  get(@Query() query: OverviewQueryDto) {
    return this.overview.overview(query.days);
  }
}
