import { Module } from '@nestjs/common';
import { AppConfigCoreModule } from '../app-config/app-config-core.module';
import { CategorySuggestionModule } from '../category-suggestions/category-suggestion.module';
import { BUDGET_REPOSITORY } from '../budgets/domain/budget.repository';
import { PrismaBudgetRepository } from '../budgets/infrastructure/prisma-budget.repository';
import { PACE_REPOSITORY } from './domain/pace.repository';
import { PrismaPaceRepository } from './infrastructure/prisma-pace.repository';
import { PaceService } from './pace.service';

/** Has its own budget repository so BudgetModule can import it without a cycle. */
@Module({
  imports: [AppConfigCoreModule, CategorySuggestionModule],
  providers: [
    PaceService,
    { provide: PACE_REPOSITORY, useClass: PrismaPaceRepository },
    { provide: BUDGET_REPOSITORY, useClass: PrismaBudgetRepository },
  ],
  exports: [PaceService],
})
export class PaceModule {}
