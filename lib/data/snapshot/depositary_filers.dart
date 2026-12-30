/// The filers, by CIK, whose listed share is an American depositary share
/// standing for several of the ordinary shares their filings count.
///
/// The price quoted is for one depositary share and every count filed is of
/// ordinary shares, so price times count overstates the company by the ratio
/// between them: BeOne at thirteen to one read as \$664B. Neither the archive
/// nor SEC's symbol list states the ratio, and ratios change — DBV's twice in
/// 2024, Akari's from 2,000 to 80,000 in 2026 — so it is not divided out here,
/// where an old one would give another false figure. What cannot be known is
/// left unknown instead.
///
/// Kept by hand, from the cover pages of the 10-Ks that mention depositary
/// shares, read in December 2026. A filer whose depositary share stands for
/// one ordinary share, as Teva's and Criteo's do, is valued correctly and
/// does not belong here. Nor does a second, foreign symbol identify one:
/// ResMed, Amcor, James Hardie and SSR Mining have those too, and their
/// counts fit their prices.
const Set<String> depositaryFilerCiks = {
  '0000897448', // Amarin, 20 ordinary shares each
  '0001479615', // Silence Therapeutics, 3
  '0001494558', // Ambow Education, 20
  '0001541157', // Akari Therapeutics, 2,000 and then 80,000
  '0001613780', // DBV Technologies, 5
  '0001651308', // BeOne Medicines, 13
  '0001671502', // Quoin Pharmaceuticals, 35
  '0001704292', // Zai Lab, 10
  '0001719714', // Mereo BioPharma, 5
  '0001888886', // Structure Therapeutics, 3
};
