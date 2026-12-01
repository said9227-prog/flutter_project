'use strict';
/**
 * AL-AWNI LAB - generates the bundled educational PDF summaries.
 * Every document is original AL-AWNI LAB text (no third-party material is
 * redistributed). Usage: node tool/generate_pdfs.cjs
 */
const fs = require('fs');
const path = require('path');

const OUT = path.join(__dirname, '..', 'assets', 'pdf');

function esc(s) {
  return s.replace(/\\/g, '\\\\').replace(/\(/g, '\\(').replace(/\)/g, '\\)');
}

function wrap(text, width) {
  const words = text.split(' ');
  const lines = [];
  let cur = '';
  words.forEach((w) => {
    if ((cur + ' ' + w).trim().length > width) {
      lines.push(cur);
      cur = w;
    } else {
      cur = (cur + ' ' + w).trim();
    }
  });
  if (cur) lines.push(cur);
  return lines;
}

function buildPdf(title, subtitle, bullets) {
  // lay out into pages
  const pages = [];
  let page = [];
  let y = 790;
  const push = (text, size, bold, indent) => {
    if (y < 70) {
      pages.push(page);
      page = [];
      y = 790;
    }
    page.push({ text, size, bold, indent, y });
    y -= size + 6;
  };
  push(title, 18, true, 0);
  y -= 4;
  push(subtitle, 10, false, 0);
  y -= 10;
  bullets.forEach((b) => {
    if (b.startsWith('#')) {
      y -= 6;
      push(b.slice(1).trim(), 13, true, 0);
      return;
    }
    wrap(b, 88).forEach((line, i) => push((i === 0 ? '- ' : '  ') + line, 11, false, 8));
  });
  pages.push(page);

  const objs = [];
  const pageIds = [];
  // 1 catalog, 2 pages, 3 font, 4 bold font
  objs[1] = '<< /Type /Catalog /Pages 2 0 R >>';
  objs[3] = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>';
  objs[4] = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>';
  let next = 5;
  pages.forEach((p, pi) => {
    let content = '';
    p.forEach((l) => {
      content += 'BT /' + (l.bold ? 'F2' : 'F1') + ' ' + l.size + ' Tf ' + (50 + l.indent) + ' ' + l.y + ' Td (' + esc(l.text) + ') Tj ET\n';
    });
    content += 'BT /F1 8 Tf 50 30 Td (AL-AWNI LAB - educational reference. Does not replace professional judgment or institutional protocols. Page ' + (pi + 1) + ' of ' + pages.length + ') Tj ET\n';
    const contentId = next++;
    const pageId = next++;
    objs[contentId] = '<< /Length ' + Buffer.byteLength(content, 'latin1') + ' >>\nstream\n' + content + 'endstream';
    objs[pageId] = '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> /Contents ' + contentId + ' 0 R >>';
    pageIds.push(pageId);
  });
  objs[2] = '<< /Type /Pages /Kids [' + pageIds.map((i) => i + ' 0 R').join(' ') + '] /Count ' + pageIds.length + ' >>';

  let out = '%PDF-1.4\n';
  const offsets = [];
  for (let i = 1; i < objs.length; i++) {
    offsets[i] = Buffer.byteLength(out, 'latin1');
    out += i + ' 0 obj\n' + objs[i] + '\nendobj\n';
  }
  const xref = Buffer.byteLength(out, 'latin1');
  out += 'xref\n0 ' + objs.length + '\n0000000000 65535 f \n';
  for (let i = 1; i < objs.length; i++) out += String(offsets[i]).padStart(10, '0') + ' 00000 n \n';
  out += 'trailer\n<< /Size ' + objs.length + ' /Root 1 0 R >>\nstartxref\n' + xref + '\n%%EOF\n';
  return Buffer.from(out, 'latin1');
}

const SUB = 'AL-AWNI LAB original educational summary - Needs Review - verify against your laboratory procedures';

const DOCS = {
  'hematology_cbc_guide.pdf': [
    'Hematology - Complete Blood Count (CBC) Quick Guide',
    [
      '#Specimen',
      'CBC is performed on whole blood anticoagulated with K2EDTA or K3EDTA (lavender top). Mix by gentle inversion immediately after collection (follow the tube manufacturer instructions for the number of inversions).',
      'Under-filled EDTA tubes and clotted samples must not be analysed; request a new specimen.',
      '#Parameters',
      'Hemoglobin, hematocrit, red cell count, MCV, MCH, MCHC, RDW, white cell count with differential, platelet count and (on many analysers) reticulocyte parameters.',
      'Reference intervals depend on age, sex, pregnancy, altitude, analyser and laboratory. Always use the intervals printed on the laboratory report.',
      '#Red cell indices (screening use only)',
      'MCV is commonly used to describe anemia as microcytic, normocytic or macrocytic. The cut-off values are laboratory specific.',
      'The Mentzer index (MCV divided by RBC count) is a screening aid only: values below 13 favour thalassemia trait and values above 13 favour iron deficiency. It does not replace confirmatory testing.',
      '#Common pre-analytical problems',
      'EDTA-dependent platelet clumping can falsely lower the platelet count. Review the blood film and re-collect in sodium citrate if clumping is suspected.',
      'Cold agglutinins, marked lipemia and very high white cell counts can interfere with hemoglobin and red cell indices.',
      'A peripheral blood film review is recommended when automated flags or unexpected results appear.',
    ],
  ],
  'chemistry_specimen_integrity.pdf': [
    'Clinical Chemistry - Specimen Integrity Essentials',
    [
      '#Separation and storage',
      'Serum or plasma should be separated from cells promptly (commonly within two hours of collection) according to the laboratory procedure.',
      'Glucose in unseparated whole blood falls because of glycolysis. A sodium fluoride (gray top) tube slows glycolysis but the inhibition is not instantaneous.',
      '#Hemolysis',
      'Hemolysis releases intracellular constituents. Potassium, LDH, AST, magnesium and phosphate may be falsely increased. Reject or comment on results according to the laboratory hemolysis index policy.',
      'Common causes: vigorous mixing, small needles, forceful syringe transfer, drawing through IV catheters, under-filled tubes and difficult collections.',
      '#Other interferences',
      'Prolonged tourniquet time and fist clenching can raise potassium and alter protein-bound analytes.',
      'Lipemia, icterus and some drugs interfere with photometric assays. Bilirubin specimens should be protected from light.',
      'Ammonia and lactate specimens need rapid transport (often on ice) and fast analysis.',
      'Lithium heparin tubes must not be used for lithium drug level measurement.',
    ],
  ],
  'microbiology_collection_basics.pdf': [
    'Microbiology - Specimen Collection Basics',
    [
      '#Blood cultures',
      'Collect before antimicrobial therapy whenever possible. Use strict skin antisepsis and disinfect the bottle septa according to policy.',
      'Adult cultures are normally collected as sets of one aerobic and one anaerobic bottle, from separate venipuncture sites. Fill volumes are defined by the bottle manufacturer.',
      'When a winged collection set is used, many manufacturers recommend inoculating the aerobic bottle first. Do not refrigerate blood culture bottles.',
      '#Urine',
      'Mid-stream clean-catch urine in a sterile container. Deliver to the laboratory promptly (commonly within two hours) or refrigerate / use a validated preservative.',
      '#Respiratory and other specimens',
      'Sputum should come from a deep cough, not saliva. Rinse the mouth with water first. Laboratories may screen sputum quality microscopically.',
      'CSF for bacterial culture must be delivered immediately at room temperature and must not be refrigerated.',
      'Use the correct transport medium for swabs and label the anatomical site and the time of collection.',
    ],
  ],
  'immunology_serology_basics.pdf': [
    'Immunology and Serology - Interpretation Basics',
    [
      '#Screening versus confirmation',
      'Screening immunoassays are designed for high sensitivity. Reactive results are repeated and confirmed with a different method according to the laboratory algorithm.',
      '#Window period',
      'Antibodies or antigens may not be detectable early after exposure. A non-reactive result during the window period does not exclude infection.',
      '#False results',
      'Biological false-positive reactions can occur (for example with autoimmune disease, pregnancy or recent vaccination, depending on the assay).',
      'Heterophile antibodies and high-dose biotin can interfere with some immunoassays.',
      '#Reporting',
      'Many assays report a signal-to-cutoff ratio or an index. The cut-off is assay specific and cannot be compared between manufacturers.',
      'Results must always be interpreted together with the clinical context and the laboratory comments.',
    ],
  ],
  'phlebotomy_order_of_draw.pdf': [
    'Phlebotomy - Order of Draw (Evacuated Tube System)',
    [
      '#Recommended sequence (CLSI-style)',
      '1. Blood culture bottles or sterile tubes.',
      '2. Sodium citrate tube (light blue) - fill to the stated volume.',
      '3. Serum tubes with or without clot activator or gel (red, gold, orange).',
      '4. Heparin tubes (green, light green).',
      '5. EDTA tubes (lavender, pink, tan, white PPT).',
      '6. Glycolytic inhibitor tubes (gray - sodium fluoride / potassium oxalate).',
      '#Why the order matters',
      'The sequence limits carry-over of additives between tubes. For example, EDTA carry-over (potassium) can falsely raise potassium and lower calcium and ALP results.',
      'Citrate tubes are drawn before other additive tubes so that coagulation tests are not affected by clot activators or heparin.',
      '#Notes',
      'If only a citrate tube is drawn with a winged set, a discard tube may be used so that the tube fills correctly.',
      'Tube colours and additives vary between manufacturers. Follow the instructions for use and the local procedure.',
    ],
  ],
  'laboratory_safety_essentials.pdf': [
    'Laboratory Safety - Essentials',
    [
      '#Standard precautions',
      'Treat all blood and body fluids as potentially infectious. Wear gloves, a laboratory coat and eye or face protection when splashes are possible.',
      'Perform hand hygiene before and after patient contact and after removing gloves.',
      '#Sharps',
      'Never recap used needles. Dispose of sharps immediately into a puncture-resistant sharps container and replace the container before it is overfilled.',
      '#Spills',
      'Contain and clean spills promptly with an approved disinfectant. Freshly prepared diluted household bleach is a commonly used option for blood spills; follow the institutional policy.',
      '#Exposure',
      'After a needlestick or splash exposure wash the area with soap and water (rinse eyes or mucous membranes with water), then report the incident immediately so that post-exposure assessment can start.',
      'Hepatitis B vaccination is recommended for staff who may be exposed to blood.',
      '#Transport',
      'Transport specimens in sealed primary containers placed in leak-proof secondary containers with absorbent material.',
    ],
  ],
  'specimen_collection_handling.pdf': [
    'Specimen Collection and Handling - Checklist',
    [
      '#Before collection',
      'Identify the patient with at least two identifiers (for example full name and date of birth) and compare them with the request and the wristband. Ask outpatients to state their details.',
      'Confirm fasting or timing requirements for the requested tests.',
      '#During collection',
      'Use the correct tube type, fill to the required volume and mix additive tubes by gentle inversion.',
      'Label tubes at the bedside immediately after collection. Never pre-label tubes.',
      '#After collection',
      'Record the collection date and time. Protect light-sensitive specimens and keep temperature-sensitive specimens as required (for example cold agglutinin samples are kept warm).',
      'Transport promptly and avoid shaking or pneumatic-tube damage that can cause hemolysis.',
      '#Rejection',
      'Typical reasons: unlabeled or mislabeled specimen, wrong container, insufficient volume, clotted anticoagulated sample, contamination, excessive delay. The laboratory manual defines the exact criteria.',
    ],
  ],
  'reference_interval_primer.pdf': [
    'Reference Guides - Reference Interval Primer',
    [
      '#Definitions',
      'Reference interval: commonly the central 95 percent of results from a defined healthy reference population (2.5th to 97.5th percentile). About 1 in 20 healthy people will fall outside it for any single test.',
      'Clinical decision limit: a threshold used to guide a medical decision (for example lipid targets). It is not a reference interval.',
      'Diagnostic threshold: a cut-off defined by a guideline for a diagnosis (for example fasting glucose or HbA1c criteria) and usually requires confirmation.',
      'Critical value: a result so abnormal that it may be life threatening and must be communicated urgently according to local policy.',
      '#Why intervals differ',
      'Age, sex, pregnancy, ethnicity, altitude, analytical method, reagent lot, instrument and units all change the interval. Use the interval supplied by the performing laboratory.',
      '#Multiple tests',
      'Because each healthy person has a 5 percent chance of an out-of-interval result per test, the more tests ordered, the higher the chance that at least one result is flagged without any disease.',
      '#Interpretation',
      'A result outside the interval is not a diagnosis. Compare with previous results, clinical findings and repeat testing when appropriate.',
    ],
  ],
};

fs.mkdirSync(OUT, { recursive: true });
Object.keys(DOCS).forEach((file) => {
  const d = DOCS[file];
  const buf = buildPdf(d[0], SUB, d[1]);
  fs.writeFileSync(path.join(OUT, file), buf);
  console.log(file, buf.length, 'bytes');
});
