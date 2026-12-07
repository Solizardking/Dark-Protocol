import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// base './' keeps asset and data URLs relative, so the built folder works at any path
// (for example protocol.darkx402.com/proofs/).
export default defineConfig({ base: './', plugins: [react()] });
