import {
  Body,
  Controller,
  Delete,
  Get,
  Header,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Post,
  Put,
  Req,
  UseGuards,
} from '@nestjs/common';
import { StaffAuthGuard } from '../staff-auth/staff-auth.guard';
import type { StaffRequest } from '../staff-auth/staff-principal';
import { AdminUserLookupService, userNotFound } from './admin-user-lookup.service';
import { StaffUserLookupDto } from './dto/staff-user-lookup.dto';

@Controller('admin/user-lookups')
@UseGuards(StaffAuthGuard)
export class AdminUserLookupController {
  constructor(private readonly userLookup: AdminUserLookupService) {}

  @Post()
  @Header('Cache-Control', 'no-store')
  async lookup(@Req() request: StaffRequest, @Body() body: StaffUserLookupDto) {
    const user = await this.userLookup.lookup(request.staff.id, body);
    if (!user) throw userNotFound();
    return user;
  }

  /** WA-P7-E01: the signed-in staff member's last lookups. */
  @Get()
  @Header('Cache-Control', 'no-store')
  async recent(@Req() request: StaffRequest) {
    return { items: await this.userLookup.recentLookups(request.staff.id) };
  }
}

/** WA-P7-E01: support actions on one account. Each one is audited with the change. */
@Controller('admin/users/:userId')
@UseGuards(StaffAuthGuard)
export class AdminUserActionsController {
  constructor(private readonly userLookup: AdminUserLookupService) {}

  @Delete('sessions')
  @HttpCode(204)
  async signOutEverywhere(
    @Req() request: StaffRequest,
    @Param('userId', ParseUUIDPipe) userId: string,
  ): Promise<void> {
    await this.userLookup.signOutEverywhere(request.staff.id, userId);
  }

  @Put('lock')
  @Header('Cache-Control', 'no-store')
  lock(
    @Req() request: StaffRequest,
    @Param('userId', ParseUUIDPipe) userId: string,
  ) {
    return this.userLookup.setLocked(request.staff.id, userId, true);
  }

  @Delete('lock')
  @Header('Cache-Control', 'no-store')
  unlock(
    @Req() request: StaffRequest,
    @Param('userId', ParseUUIDPipe) userId: string,
  ) {
    return this.userLookup.setLocked(request.staff.id, userId, false);
  }
}
