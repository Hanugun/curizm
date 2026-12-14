import { Test, TestingModule } from '@nestjs/testing';
import { AppController } from './app.controller';

describe('AppController', () => {
  let appController: AppController;

  beforeEach(async () => {
    const app: TestingModule = await Test.createTestingModule({
      controllers: [AppController],
    }).compile();

    appController = app.get<AppController>(AppController);
  });

  describe('getExample', () => {
    it('returns the example response', () => {
      expect(appController.getExample()).toEqual({
        message: 'This is an example response',
      });
    });
  });
});
