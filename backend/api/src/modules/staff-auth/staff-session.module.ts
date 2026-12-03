import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { StaffAuthGuard } from './staff-auth.guard';
import { StaffSessionController } from './staff-session.controller';

@Module({
  imports: [AuthModule],
  controllers: [StaffSessionController],
  providers: [StaffAuthGuard],
})
export class StaffSessionModule {}
