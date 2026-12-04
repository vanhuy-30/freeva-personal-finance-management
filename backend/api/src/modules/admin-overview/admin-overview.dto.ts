import { Type } from 'class-transformer';
import { IsIn } from 'class-validator';

export const OVERVIEW_DAYS = [7, 30, 90] as const;

/** WA-P7-E01: window of "Người dùng mới mỗi ngày". */
export class OverviewQueryDto {
  @Type(() => Number) @IsIn(OVERVIEW_DAYS) days: number = 30;
}
