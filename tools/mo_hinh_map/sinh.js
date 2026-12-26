// Số ngẫu nhiên có hạt: cùng một hạt thì ra cùng một map.
var Sinh = (function () {
  const ng = h => () => { h = (h + 0x6D2B79F5) | 0; let t = Math.imul(h ^ (h >>> 15), 1 | h); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  return { ng };
})();
if (typeof module !== 'undefined') module.exports = Sinh;
