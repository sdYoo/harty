import { Module } from '@nestjs/common';
import { HttpModule } from '@nestjs/axios';
import { WelfareBenefitController } from './welfare-benefit.controller';
import { WelfareBenefitService } from './welfare-benefit.service';
import { DataGoKrService } from './data-go-kr.service';

@Module({
  imports: [
    HttpModule.register({
      timeout: 10000,
      maxRedirects: 3,
    }),
  ],
  controllers: [WelfareBenefitController],
  providers: [WelfareBenefitService, DataGoKrService],
})
export class WelfareBenefitModule {}
