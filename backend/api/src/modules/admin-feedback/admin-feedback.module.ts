import { Module } from '@nestjs/common';
import { StaffAuthGuard } from '../staff-auth/staff-auth.guard';
import { AdminFeedbackController } from './admin-feedback.controller';
import { AdminFeedbackRepository } from './admin-feedback.repository';

@Module({
  controllers: [AdminFeedbackController],
  providers: [StaffAuthGuard, AdminFeedbackRepository],
})
export class AdminFeedbackModule {}
