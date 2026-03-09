import { Module } from '@nestjs/common';
import { RehabCenterController } from './rehab-center.controller';
import { RehabCenterService } from './rehab-center.service';

@Module({
  controllers: [RehabCenterController],
  providers: [RehabCenterService],
})
export class RehabCenterModule {}
