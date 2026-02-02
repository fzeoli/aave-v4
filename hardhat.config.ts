import {HardhatUserConfig} from 'hardhat/config';

const config: HardhatUserConfig = {
  solidity: {
    version: '0.8.28',
    settings: {
      optimizer: {
        enabled: true,
        runs: 100,
      },
      evmVersion: 'cancun',
      metadata: {
        bytecodeHash: 'none',
      },
    },
  },
  paths: {
    sources: './src',
    tests: {
      solidity: './tests',
    },
    artifacts: './artifacts',
    cache: './cache',
  },
};

export default config;
