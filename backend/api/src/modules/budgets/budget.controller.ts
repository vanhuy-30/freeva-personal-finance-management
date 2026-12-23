import {
  Body, Controller, Delete, Get, Header, HttpCode, Put, Query, Req, UseFilters, UseGuards,
} from '@nestjs/common';
import { AuthGuard, type AuthRequest } from '../auth/auth.guard';
import { PaceService } from '../pace/pace.service';
import { BudgetExceptionFilter } from './budget-exception.filter';
import { BudgetQueryDto, DeleteBudgetDto, PutBudgetDto } from './budget.dto';
import { BudgetService } from './budget.service';

@Controller('v1/budgets')
@UseGuards(AuthGuard)
@UseFilters(BudgetExceptionFilter)
export class BudgetController {
  constructor(private readonly budgets: BudgetService, private readonly pace: PaceService) {}

  @Get('current') @Header('Cache-Control', 'no-store')
  async current(@Req() req: AuthRequest, @Query() query: BudgetQueryDto) {
    const result = await this.budgets.current(req.session.userId, query);
    // The pace only speaks about the month in progress.
    const pace = query.applyTo === 'default' ? null : await this.pace.current(req.session.userId);
    return { ...result, pace: pace && pace.period.from === result.period.from ? pace : null };
  }

  @Put('current') @Header('Cache-Control', 'no-store')
  put(@Req() req: AuthRequest, @Body() body: PutBudgetDto) {
    return this.budgets.put(req.session.userId, body);
  }

  @Delete('current') @HttpCode(204) @Header('Cache-Control', 'no-store')
  delete(@Req() req: AuthRequest, @Query() query: DeleteBudgetDto) {
    return this.budgets.delete(req.session.userId, query);
  }
}
