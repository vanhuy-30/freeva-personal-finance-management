import { Type } from 'class-transformer';
import { IsIn, IsInt, IsOptional, Max, Min } from 'class-validator';
import { FEEDBACK_KINDS, FEEDBACK_TOPICS } from '../feedback/domain/feedback';

export const FEEDBACK_STATUSES = ['open', 'handled', 'all'] as const;

/** WA-P7-E01: filters on Góp ý. Defaults to what still needs handling. */
export class FeedbackQueryDto {
  @IsOptional() @IsIn(FEEDBACK_KINDS) kind?: (typeof FEEDBACK_KINDS)[number];
  @IsOptional() @IsIn(FEEDBACK_TOPICS) topic?: (typeof FEEDBACK_TOPICS)[number];
  @IsIn(FEEDBACK_STATUSES) status: (typeof FEEDBACK_STATUSES)[number] = 'open';
  @Type(() => Number) @IsInt() @Min(1) @Max(100_000) page = 1;
  @Type(() => Number) @IsInt() @Min(1) @Max(500) pageSize = 50;
}
