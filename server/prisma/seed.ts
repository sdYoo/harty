import 'dotenv/config';
import { PrismaClient } from '@prisma/client';
import { PrismaPg } from '@prisma/adapter-pg';
import * as bcrypt from 'bcrypt';

const adapter = new PrismaPg({
  connectionString: process.env.DATABASE_URL!,
});
const prisma = new PrismaClient({ adapter });

async function main() {
  // 테스트 유저
  const hashedPassword = await bcrypt.hash('Test1234', 10);
  const user = await prisma.user.upsert({
    where: { email: 'test@harty.com' },
    update: {},
    create: {
      email: 'test@harty.com',
      nickname: '테스트유저',
      password: hashedPassword,
    },
  });
  console.log('Seed user created:', user.email);

  // 도화동 주민센터 장애인 복지 혜택 (data.go.kr 공공서비스 API 필드 구조 기반)
  const benefits = [
    {
      serviceId: 'WLF001',
      serviceName: '장애인 활동지원 서비스',
      servicePurpose: '신체적·정신적 장애로 혼자 일상생활이 어려운 장애인에게 활동보조, 방문간호 등 서비스를 제공하여 자립생활 지원',
      supportType: '바우처',
      targetGroup: '만 6세 이상 ~ 만 65세 미만 등록 장애인 (장애인활동지원 등급 인정자)',
      selectionCriteria: '서비스 지원 종합조사 결과 활동지원 등급을 받은 장애인',
      supportContent: '월 최대 258시간 활동보조 서비스 제공 (시간당 17,270원), 방문간호·방문목욕 포함',
      applyMethod: '거주지 읍·면·동 주민센터 방문 신청 또는 복지로(www.bokjiro.go.kr) 온라인 신청',
      applyDeadline: '연중 수시 신청',
      applyUrl: 'https://www.bokjiro.go.kr',
      contactInfo: '인천 미추홀구 도화동 주민센터 032-880-7590 / 보건복지콜센터 129',
      governingOrg: '보건복지부',
      departmentName: '인천광역시 미추홀구 도화동 주민센터',
      region: '인천 미추홀구 도화동',
      category: 'DISABILITY',
    },
    {
      serviceId: 'WLF002',
      serviceName: '장애아동 발달재활 서비스',
      servicePurpose: '성장기 장애아동에게 언어·청능·미술·음악·행동·놀이·심리 등 재활 서비스를 제공하여 기능 향상과 행동 발달 지원',
      supportType: '바우처',
      targetGroup: '만 18세 미만 장애아동 (시각·청각·언어·지적·자폐성·뇌병변 장애, 기준중위소득 180% 이하)',
      selectionCriteria: '장애인으로 등록된 만 18세 미만 아동, 소득 기준 충족',
      supportContent: '월 14만원~22만원 바우처 지급 (소득 구간별 차등), 재활치료 기관에서 이용',
      applyMethod: '거주지 읍·면·동 주민센터 방문 신청',
      applyDeadline: '연중 수시 신청',
      applyUrl: 'https://www.bokjiro.go.kr',
      contactInfo: '인천 미추홀구 도화동 주민센터 032-880-7590',
      governingOrg: '보건복지부',
      departmentName: '인천광역시 미추홀구 도화동 주민센터',
      region: '인천 미추홀구 도화동',
      category: 'DISABILITY',
    },
    {
      serviceId: 'WLF003',
      serviceName: '장애인 보조기기 지원',
      servicePurpose: '장애인의 생활 편의 및 이동 지원을 위해 보조기기를 교부·수리·대여',
      supportType: '현물',
      targetGroup: '등록 장애인 (기준중위소득 100% 이하 우선 지원)',
      selectionCriteria: '장애 유형별 필요 보조기기 심사 후 지원 결정',
      supportContent: '욕창예방매트리스, 보행차, 휠체어, 음성시계, 보청기 등 품목별 교부 (최대 200만원 한도)',
      applyMethod: '거주지 읍·면·동 주민센터 방문 신청 또는 보조기기센터 상담',
      applyDeadline: '연중 수시 (예산 소진 시 마감)',
      applyUrl: null,
      contactInfo: '인천 미추홀구 도화동 주민센터 032-880-7590 / 장애인보조기기센터 1670-5529',
      governingOrg: '보건복지부',
      departmentName: '인천광역시 미추홀구 도화동 주민센터',
      region: '인천 미추홀구 도화동',
      category: 'DISABILITY',
    },
    {
      serviceId: 'WLF004',
      serviceName: '장애인 건강주치의 서비스',
      servicePurpose: '장애인이 건강주치의를 선택하여 만성질환 등 건강관리를 포괄적으로 받을 수 있도록 지원',
      supportType: '바우처',
      targetGroup: '중증장애인 (장애의 정도가 심한 장애인)',
      selectionCriteria: '중증장애인 등록자',
      supportContent: '주치의 만성질환·장애관리, 방문진료 연 12회, 전화상담 연 18회, 본인부담 없음',
      applyMethod: '건강주치의 참여 의료기관 방문 신청',
      applyDeadline: '연중 수시',
      applyUrl: null,
      contactInfo: '국민건강보험공단 1577-1000',
      governingOrg: '보건복지부',
      departmentName: '인천광역시 미추홀구 도화동 주민센터',
      region: '인천 미추홀구 도화동',
      category: 'REHABILITATION',
    },
    {
      serviceId: 'WLF005',
      serviceName: '장애인 자립생활 체험홈',
      servicePurpose: '시설 거주 장애인 또는 재가 장애인에게 자립생활 체험 기회를 제공하여 지역사회 독립생활 준비 지원',
      supportType: '현물',
      targetGroup: '등록 장애인 (지역사회 자립을 희망하는 자)',
      selectionCriteria: '자립 의지가 있는 장애인, 자립생활센터 상담 후 결정',
      supportContent: '최대 3년간 체험홈 거주 지원, 자립생활 기술 훈련, 지역사회 연계',
      applyMethod: '인천 미추홀구 장애인자립생활센터 방문 또는 전화 상담',
      applyDeadline: '수시 (정원 내)',
      applyUrl: null,
      contactInfo: '인천 미추홀구 장애인자립생활센터 032-431-5555',
      governingOrg: '인천광역시 미추홀구',
      departmentName: '인천광역시 미추홀구 도화동 주민센터',
      region: '인천 미추홀구 도화동',
      category: 'WELFARE',
    },
  ];

  for (const benefit of benefits) {
    await prisma.welfareBenefit.upsert({
      where: { serviceId: benefit.serviceId },
      update: benefit,
      create: benefit,
    });
  }
  console.log(`Seeded ${benefits.length} welfare benefits for 도화동`);

  // 도화동 근처 재활센터/병원 (인천 미추홀구 일대)
  const rehabCenters = [
    {
      name: '인천재활의학과의원',
      type: 'HOSPITAL',
      address: '인천 미추홀구 경인로 229',
      phone: '032-866-7582',
      latitude: 37.4563,
      longitude: 126.6632,
      region: '인천 미추홀구 도화동',
      specialties: ['재활의학', '물리치료', '작업치료'],
    },
    {
      name: '미추홀장애인종합복지관',
      type: 'WELFARE_CENTER',
      address: '인천 미추홀구 매소홀로 488번길 24',
      phone: '032-880-2900',
      latitude: 37.4485,
      longitude: 126.6558,
      region: '인천 미추홀구 도화동',
      specialties: ['직업재활', '사회재활', '장애인복지'],
    },
    {
      name: '인하대병원 재활의학과',
      type: 'HOSPITAL',
      address: '인천 미추홀구 인하로 27',
      phone: '032-890-2480',
      latitude: 37.4506,
      longitude: 126.6572,
      region: '인천 미추홀구 신흥동',
      specialties: ['재활의학', '신경재활', '근골격재활', '연하재활'],
    },
    {
      name: '인천시장애인재활센터',
      type: 'REHAB_CENTER',
      address: '인천 미추홀구 독배로 305',
      phone: '032-431-8891',
      latitude: 37.4521,
      longitude: 126.6701,
      region: '인천 미추홀구 도화동',
      specialties: ['물리치료', '작업치료', '언어치료', '심리치료'],
    },
    {
      name: '행복한재활의학과의원',
      type: 'HOSPITAL',
      address: '인천 미추홀구 수봉로 12',
      phone: '032-578-0011',
      latitude: 37.4538,
      longitude: 126.6489,
      region: '인천 미추홀구 숭의동',
      specialties: ['재활의학', '통증치료', '물리치료'],
    },
    {
      name: '미추홀구보건소 재활보건팀',
      type: 'WELFARE_CENTER',
      address: '인천 미추홀구 독배로 468',
      phone: '032-880-5427',
      latitude: 37.4590,
      longitude: 126.6620,
      region: '인천 미추홀구 도화동',
      specialties: ['장애인건강관리', '방문재활', '보조기기 상담'],
    },
    {
      name: '새빛발달재활센터',
      type: 'REHAB_CENTER',
      address: '인천 미추홀구 경인로 195',
      phone: '032-865-3377',
      latitude: 37.4548,
      longitude: 126.6610,
      region: '인천 미추홀구 도화동',
      specialties: ['언어치료', '감각통합치료', '놀이치료', '발달재활'],
    },
  ];

  for (const center of rehabCenters) {
    const existing = await prisma.rehabCenter.findFirst({
      where: { name: center.name, address: center.address },
    });
    if (!existing) {
      await prisma.rehabCenter.create({ data: center });
    }
  }
  console.log(`Seeded ${rehabCenters.length} rehab centers for 도화동`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
