import { Controller, Get } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';

@ApiTags('example')
@Controller()
export class AppController {
  @Get('/example')
  @ApiOperation({ summary: 'Get an example response' })
  getExample() {
    return { message: 'This is an example response' };
  }
}
