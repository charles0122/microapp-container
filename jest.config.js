module.exports = {
  roots: ['<rootDir>'],
  testMatch: [
    '**/__tests__/**/*.+(ts|tsx|js)',
    '**/?(*.)+(spec|test).+(ts|tsx|js)',
  ],
  transform: {
    '^.+\\.(ts|tsx)$': 'ts-jest',
  },
  collectCoverageFrom: [
    'packages/**/src/**/*.+(ts|tsx)',
    'services/**/src/**/*.ts',
    'web/**/src/**/*.+(ts|tsx)',
    '!**/*.d.ts',
    '!**/node_modules/**',
  ],
  coverageThreshold: {
    global: {
      branches: 70,
      functions: 80,
      lines: 80,
      statements: 80,
    },
  },
  moduleNameMapper: {
    '^@microapp/(.*)$': '<rootDir>/packages/$1/src',
    '^@microapp/core-runtime$': '<rootDir>/packages/core-runtime/src',
    '^@microapp/shared-types$': '<rootDir>/packages/shared-types/src',
  },
  setupFilesAfterEnv: ['<rootDir>/jest.setup.js'],
  testEnvironment: 'jsdom',
  verbose: true,
};