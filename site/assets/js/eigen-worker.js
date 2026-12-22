/**
 * Spectral worker — the Hofstadter Hamiltonian is diagonalised by a complex
 * Hermitian Jacobi sweep, which is O(n³) in the lattice size. Running it in
 * a worker keeps the page responsive while the spectrum is computed.
 */
import { buildHofstadter, hermitianEigen } from './physics.js';

self.onmessage = (e) => {
  const { id, L, nv, alpha, W } = e.data || {};
  try {
    const { re, im, n } = buildHofstadter(L, nv, alpha, W);
    const { values } = hermitianEigen(re, im, n);
    self.postMessage({ id, values: Array.from(values), n });
  } catch (err) {
    self.postMessage({ id, error: String((err && err.message) || err) });
  }
};
