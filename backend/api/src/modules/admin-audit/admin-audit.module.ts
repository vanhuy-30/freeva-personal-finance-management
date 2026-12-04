import { Module } from '@nestjs/common';
import { StaffAuthGuard } from '../staff-auth/staff-auth.guard';
import { AdminAuditController } from './admin-audit.controller';
import { AdminAuditRepository } from './admin-audit.repository';

@Module({
  controllers: [AdminAuditController],
  providers: [StaffAuthGuard, AdminAuditRepository],
})
export class AdminAuditModule {}
