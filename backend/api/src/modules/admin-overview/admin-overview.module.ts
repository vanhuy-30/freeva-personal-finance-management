import { Module } from '@nestjs/common';
import { StaffAuthGuard } from '../staff-auth/staff-auth.guard';
import { AdminOverviewController } from './admin-overview.controller';
import { AdminOverviewRepository } from './admin-overview.repository';

@Module({
  controllers: [AdminOverviewController],
  providers: [StaffAuthGuard, AdminOverviewRepository],
})
export class AdminOverviewModule {}
