import { Injectable, Logger, OnApplicationBootstrap, OnModuleDestroy } from '@nestjs/common';
import { PausedAccountService } from '../paused-account.service';

/** BE-P6-005: hourly sweep for accounts paused long enough to warn or delete. */
@Injectable()
export class PausedAccountWorker implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(PausedAccountWorker.name);
  private timer?: NodeJS.Timeout;
  private running?: Promise<void>;

  constructor(private readonly paused: PausedAccountService) {}

  onApplicationBootstrap(): void {
    if (process.env.NODE_ENV === 'test') return;
    this.timer = setInterval(() => void this.flush(), 3_600_000);
    this.timer.unref();
  }

  async onModuleDestroy(): Promise<void> {
    if (this.timer) clearInterval(this.timer);
    await this.running;
  }

  flush(): Promise<void> {
    if (this.running) return this.running;
    this.running = this.tick().finally(() => {
      this.running = undefined;
    });
    return this.running;
  }

  private async tick(): Promise<void> {
    try {
      const { warned, deleted } = await this.paused.run();
      if (warned > 0 || deleted > 0) this.logger.log({ warned, deleted }, 'account.paused.run');
    } catch (error) {
      this.logger.warn({ code: error instanceof Error ? error.name : 'unknown' }, 'account.paused.run.failed');
    }
  }
}
