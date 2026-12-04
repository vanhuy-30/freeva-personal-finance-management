import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { StaffAuthGuard } from './staff-auth.guard';
import { StaffSessionController } from './staff-session.controller';
import { StaffSessionService } from './staff-session.service';

@Module({
  imports: [AuthModule],
  controllers: [StaffSessionController],
  providers: [StaffAuthGuard, StaffSessionService],
})
export class StaffSessionModule {}
