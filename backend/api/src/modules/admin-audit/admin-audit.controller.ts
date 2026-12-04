import { Controller, Get, Header, Query, UseGuards } from '@nestjs/common';
import { StaffAuthGuard } from '../staff-auth/staff-auth.guard';
import { AuditEventQueryDto } from './admin-audit.dto';
import { AdminAuditRepository } from './admin-audit.repository';

@Controller('admin/audit-events')
@UseGuards(StaffAuthGuard)
export class AdminAuditController {
  constructor(private readonly audit: AdminAuditRepository) {}

  @Get()
  @Header('Cache-Control', 'no-store')
  list(@Query() query: AuditEventQueryDto) {
    return this.audit.list(query);
  }
}
