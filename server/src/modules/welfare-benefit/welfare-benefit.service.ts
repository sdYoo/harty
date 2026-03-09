import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { ConfigService } from '@nestjs/config';
import { DataGoKrService, NormalizedBenefit } from './data-go-kr.service';

@Injectable()
export class WelfareBenefitService {
  private readonly logger = new Logger(WelfareBenefitService.name);

  constructor(
    private prisma: PrismaService,
    private configService: ConfigService,
    private dataGoKrService: DataGoKrService,
  ) {}

  /** API 키가 설정되어 있으면 실제 API, 없으면 DB seed 데이터 사용 */
  private get useRealApi(): boolean {
    return !!this.configService.get<string>('DATA_GO_KR_API_KEY');
  }

  async findByRegion(region: string, category?: string) {
    if (this.useRealApi) {
      return this.fetchFromApi(region);
    }
    return this.fetchFromDb(region, category);
  }

  async findAll(page = 1, limit = 20) {
    if (this.useRealApi) {
      return this.fetchAllFromApi(page, limit);
    }
    return this.fetchAllFromDb(page, limit);
  }

  async findOne(id: string) {
    return this.prisma.welfareBenefit.findUnique({ where: { id } });
  }

  // ── 실제 data.go.kr API 호출 ──

  private async fetchFromApi(keyword: string) {
    try {
      const { items } = await this.dataGoKrService.fetchDisabilityServices(
        1,
        20,
        keyword.includes('장애') ? undefined : undefined,
      );

      // API 결과를 DB 모델과 동일한 형태로 매핑
      return items.map((item) => this.toResponseFormat(item, keyword));
    } catch (error) {
      this.logger.warn(
        'data.go.kr API 실패, DB 폴백 사용',
        (error as Error).message,
      );
      return this.fetchFromDb(keyword);
    }
  }

  private async fetchAllFromApi(page: number, limit: number) {
    try {
      const { items, total } =
        await this.dataGoKrService.fetchDisabilityServices(page, limit);

      return {
        data: items.map((item) => this.toResponseFormat(item)),
        meta: { page, limit, total },
      };
    } catch (error) {
      this.logger.warn(
        'data.go.kr API 실패, DB 폴백 사용',
        (error as Error).message,
      );
      return this.fetchAllFromDb(page, limit);
    }
  }

  /** NormalizedBenefit → 클라이언트 응답 형식 */
  private toResponseFormat(item: NormalizedBenefit, region?: string) {
    return {
      id: item.serviceId,
      serviceId: item.serviceId,
      serviceName: item.serviceName,
      servicePurpose: item.servicePurpose,
      supportType: item.supportType,
      targetGroup: item.targetGroup,
      supportContent: item.supportContent,
      applyMethod: item.applyMethod,
      applyDeadline: item.applyDeadline,
      applyUrl: item.applyUrl,
      contactInfo: item.contactInfo,
      governingOrg: item.governingOrg,
      departmentName: item.departmentName,
      region: region ?? '전국',
      category: 'DISABILITY',
    };
  }

  // ── DB 폴백 (seed 데이터) ──

  private async fetchFromDb(region: string, category?: string) {
    const where: any = {
      region: { contains: region },
      isActive: true,
    };
    if (category) {
      where.category = category;
    }

    return this.prisma.welfareBenefit.findMany({
      where,
      orderBy: { createdAt: 'desc' },
    });
  }

  private async fetchAllFromDb(page: number, limit: number) {
    const skip = (page - 1) * limit;

    const [benefits, total] = await Promise.all([
      this.prisma.welfareBenefit.findMany({
        where: { isActive: true },
        skip,
        take: limit,
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.welfareBenefit.count({ where: { isActive: true } }),
    ]);

    return {
      data: benefits,
      meta: { page, limit, total },
    };
  }
}
