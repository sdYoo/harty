import { Controller, Get, Param, Query } from '@nestjs/common';
import { WelfareBenefitService } from './welfare-benefit.service';

@Controller('welfare-benefits')
export class WelfareBenefitController {
  constructor(private service: WelfareBenefitService) {}

  @Get()
  findAll(
    @Query('page') page?: string,
    @Query('limit') limit?: string,
    @Query('region') region?: string,
    @Query('category') category?: string,
  ) {
    if (region) {
      return this.service.findByRegion(region, category);
    }
    return this.service.findAll(
      page ? parseInt(page, 10) : 1,
      limit ? parseInt(limit, 10) : 20,
    );
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.service.findOne(id);
  }
}
