import { Body, Controller, Delete, Get, Header, HttpCode, Param, ParseUUIDPipe, Post, Put, Query, Req, UseGuards } from '@nestjs/common';
import { StaffAuthGuard } from '../staff-auth/staff-auth.guard';
import type { StaffRequest } from '../staff-auth/staff-principal';
import { PublicFaqQueryDto, ReorderFaqDto, SaveFaqItemDto } from './faq.dto';
import { FaqRepository } from './faq.repository';

/** WA-P7-E01: published FAQ for the app (Câu hỏi thường gặp) and the web (Hỏi đáp, trang chủ). No session. */
@Controller('v1/faq')
export class PublicFaqController {
  constructor(private readonly faq: FaqRepository) {}

  @Get()
  @Header('Cache-Control', 'public, max-age=60')
  list(@Query() query: PublicFaqQueryDto) {
    return this.faq.published(query);
  }
}

/** WA-P7-E01: Nội dung on web admin. Every change is audited. */
@Controller('admin/faq')
@UseGuards(StaffAuthGuard)
export class AdminFaqController {
  constructor(private readonly faq: FaqRepository) {}

  @Get()
  @Header('Cache-Control', 'no-store')
  list() {
    return this.faq.list();
  }

  @Post()
  @Header('Cache-Control', 'no-store')
  create(@Req() request: StaffRequest, @Body() body: SaveFaqItemDto) {
    return this.faq.create(request.staff.id, body);
  }

  @Put('order')
  @Header('Cache-Control', 'no-store')
  reorder(@Req() request: StaffRequest, @Body() body: ReorderFaqDto) {
    return this.faq.reorder(request.staff.id, body.ids);
  }

  @Put(':id')
  @Header('Cache-Control', 'no-store')
  update(@Req() request: StaffRequest, @Param('id', ParseUUIDPipe) id: string, @Body() body: SaveFaqItemDto) {
    return this.faq.update(request.staff.id, id, body);
  }

  @Delete(':id')
  @HttpCode(204)
  async remove(@Req() request: StaffRequest, @Param('id', ParseUUIDPipe) id: string): Promise<void> {
    await this.faq.remove(request.staff.id, id);
  }
}
