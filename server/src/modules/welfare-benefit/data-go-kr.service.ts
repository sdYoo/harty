import { Injectable, Logger } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { ConfigService } from '@nestjs/config';
import { firstValueFrom } from 'rxjs';

/** data.go.kr 공공서비스 API 응답의 개별 항목 */
export interface Gov24ServiceItem {
  서비스ID: string;
  서비스명: string;
  지원유형: string;
  서비스목적요약: string;
  지원대상: string;
  선정기준: string;
  지원내용: string;
  신청방법: string;
  신청기한: string;
  상세조회URL: string;
  소관기관코드: string;
  소관기관명: string;
  부서명: string;
  소관기관유형: string;
  사용자구분: string;
  서비스분야: string;
  접수기관: string;
  전화문의: string;
}

export interface Gov24ApiResponse {
  page: number;
  perPage: number;
  totalCount: number;
  currentCount: number;
  matchCount: number;
  data: Gov24ServiceItem[];
}

/** 내부 정규화된 복지 혜택 형식 */
export interface NormalizedBenefit {
  serviceId: string;
  serviceName: string;
  servicePurpose: string;
  supportType: string;
  targetGroup: string;
  selectionCriteria: string;
  supportContent: string;
  applyMethod: string;
  applyDeadline: string | null;
  applyUrl: string | null;
  contactInfo: string;
  governingOrg: string;
  departmentName: string;
}

@Injectable()
export class DataGoKrService {
  private readonly logger = new Logger(DataGoKrService.name);
  private readonly baseUrl = 'https://api.odcloud.kr/api/gov24/v3';

  constructor(
    private readonly httpService: HttpService,
    private readonly configService: ConfigService,
  ) {}

  private get serviceKey(): string {
    const key = this.configService.get<string>('DATA_GO_KR_API_KEY');
    if (!key) {
      throw new Error('DATA_GO_KR_API_KEY 환경변수가 설정되지 않았습니다.');
    }
    return key;
  }

  /**
   * 장애인 관련 공공서비스 목록 조회
   * 서비스분야 '장애인' 또는 서비스명 키워드로 필터링
   */
  async fetchDisabilityServices(
    page = 1,
    perPage = 20,
    keyword?: string,
  ): Promise<{ items: NormalizedBenefit[]; total: number }> {
    try {
      const params: Record<string, string | number> = {
        page,
        perPage,
        returnType: 'JSON',
        serviceKey: this.serviceKey,
      };

      // 장애인 관련 서비스 필터
      if (keyword) {
        params['cond[서비스명::LIKE]'] = keyword;
      } else {
        params['cond[서비스분야::LIKE]'] = '장애인';
      }

      this.logger.log(
        `data.go.kr API 호출: page=${page}, perPage=${perPage}, keyword=${keyword ?? '장애인'}`,
      );

      const response = await firstValueFrom(
        this.httpService.get<Gov24ApiResponse>(
          `${this.baseUrl}/serviceList`,
          { params },
        ),
      );

      const { data: apiData } = response;

      const items = apiData.data.map((item) => this.normalize(item));

      this.logger.log(
        `data.go.kr 응답: ${apiData.matchCount}건 중 ${items.length}건 반환`,
      );

      return {
        items,
        total: apiData.matchCount,
      };
    } catch (error) {
      this.logger.error('data.go.kr API 호출 실패', error);
      throw error;
    }
  }

  /**
   * 특정 지원유형(바우처/현금/현물)으로 필터링
   */
  async fetchByServiceField(
    field: string,
    page = 1,
    perPage = 20,
  ): Promise<{ items: NormalizedBenefit[]; total: number }> {
    try {
      const params: Record<string, string | number> = {
        page,
        perPage,
        returnType: 'JSON',
        serviceKey: this.serviceKey,
        'cond[서비스분야::LIKE]': field,
      };

      const response = await firstValueFrom(
        this.httpService.get<Gov24ApiResponse>(
          `${this.baseUrl}/serviceList`,
          { params },
        ),
      );

      const { data: apiData } = response;
      const items = apiData.data.map((item) => this.normalize(item));

      return { items, total: apiData.matchCount };
    } catch (error) {
      this.logger.error(`data.go.kr 서비스분야(${field}) 조회 실패`, error);
      throw error;
    }
  }

  /** 한글 필드 → 영문 정규화 */
  private normalize(item: Gov24ServiceItem): NormalizedBenefit {
    return {
      serviceId: item.서비스ID,
      serviceName: item.서비스명,
      servicePurpose: item.서비스목적요약 || '',
      supportType: this.normalizeSupportType(item.지원유형),
      targetGroup: item.지원대상 || '',
      selectionCriteria: item.선정기준 || '',
      supportContent: item.지원내용 || '',
      applyMethod: item.신청방법 || '',
      applyDeadline: item.신청기한 || null,
      applyUrl: item.상세조회URL || null,
      contactInfo: item.전화문의 || '',
      governingOrg: item.소관기관명 || '',
      departmentName: item.부서명 || '',
    };
  }

  /** 지원유형 정규화: "현금(감면)" → "현금", "현물+바우처" → "바우처" 등 */
  private normalizeSupportType(raw: string): string {
    if (!raw) return '기타';
    if (raw.includes('바우처')) return '바우처';
    if (raw.includes('현금')) return '현금';
    if (raw.includes('현물')) return '현물';
    return raw.length > 10 ? raw.substring(0, 10) : raw;
  }
}
