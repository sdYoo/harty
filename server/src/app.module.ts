import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { PrismaModule } from './prisma/prisma.module';
import { AuthModule } from './modules/auth/auth.module';
import { CommunityModule } from './modules/community/community.module';
import { PostModule } from './modules/post/post.module';
import { ReactionModule } from './modules/reaction/reaction.module';
import { ReportModule } from './modules/report/report.module';
import { WelfareBenefitModule } from './modules/welfare-benefit/welfare-benefit.module';
import { RehabCenterModule } from './modules/rehab-center/rehab-center.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    PrismaModule,
    AuthModule,
    CommunityModule,
    PostModule,
    ReactionModule,
    ReportModule,
    WelfareBenefitModule,
    RehabCenterModule,
  ],
})
export class AppModule {}
