import '../../core/utils/bi.dart';
import '../../domain/entities/entities.dart';

const List<String> _src = ['clsi', 'who_phleb', 'mayo', 'arup'];

const Bi _labSpecific = Bi(
  'يختلف حسب المختبر والتحليل؛ راجع دليل المختبر.',
  'Varies by laboratory and assay; consult the laboratory manual.',
);

/// Specimen types with collection, handling and rejection information.
const List<SpecimenType> seedSpecimens = [
  SpecimenType(
    id: 'whole_blood',
    name: Bi('الدم الكامل', 'Whole blood'),
    icon: 'bloodtype',
    container: Bi(
      'أنبوب مفرغ بمانع تخثر مناسب (مثل EDTA للتعداد) أو زجاجة زرع دم أو محقنة مهيَّرنة لغازات الدم.',
      'Evacuated tube with the appropriate anticoagulant (for example EDTA for CBC), a blood culture bottle, or a heparinised syringe for blood gases.',
    ),
    method: Bi(
      'بزل وريدي بعد تعريف المريض وتطهير الموضع، مع الالتزام بترتيب السحب. وخز الإصبع أو الكعب للعينات الصغيرة حسب البروتوكول.',
      'Venipuncture after patient identification and site antisepsis, following the order of draw. Finger or heel capillary puncture for small samples per protocol.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'نقل بدرجة حرارة الغرفة ما لم يُطلب غير ذلك، وتجنب الاهتزاز الشديد.',
      'Transport at room temperature unless otherwise specified; avoid vigorous shaking.',
    ),
    storage: Bi(
      'يحدد ظروف التخزين الفحص المطلوب؛ لا تُبرد زجاجات زرع الدم.',
      'Storage depends on the requested test; do not refrigerate blood culture bottles.',
    ),
    stability: _labSpecific,
    rejection: Bi(
      'عينة غير معنونة أو خاطئة التعريف، أنبوب خاطئ، تخثر في أنبوب بمانع تخثر، حجم غير كافٍ، تأخر مفرط، انحلال دم غير مقبول للفحص.',
      'Unlabeled or misidentified specimen, wrong tube, clot in an anticoagulated tube, insufficient volume, excessive delay, hemolysis unacceptable for the test.',
    ),
    testIds: ['cbc', 'retic', 'esr', 'hba1c', 'bloodcx', 'abo', 'fvl'],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'serum',
    name: Bi('المصل', 'Serum'),
    icon: 'drop',
    container: Bi(
      'أنبوب أحمر أو ذهبي (SST) أو برتقالي (مصل سريع) دون مانع تخثر سائل.',
      'Red, gold (SST) or orange (rapid serum) tube without a liquid anticoagulant.',
    ),
    method: Bi(
      'سحب وريدي ثم ترك الدم ليتخثر بالكامل ثم الطرد المركزي وفق تعليمات الشركة المصنعة.',
      'Venous collection, allow complete clotting, then centrifuge per the manufacturer instructions.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'يُفصل المصل عن الخلايا في وقت قصير (عادةً خلال ساعتين) ويُنقل وفق متطلبات الفحص.',
      'Separate serum from cells promptly (commonly within 2 hours) and transport per the test requirements.',
    ),
    storage: Bi(
      'بالتبريد 2–8 °م لفترات قصيرة أو بالتجميد للفترات الأطول بحسب ثبات المادة المقاسة.',
      'Refrigerated (2–8 °C) for short periods or frozen for longer storage, according to analyte stability.',
    ),
    stability: Bi(
      'خاص بكل مادة مقاسة؛ راجع جداول الثبات في المختبر.',
      'Analyte specific; consult the laboratory stability tables.',
    ),
    rejection: Bi(
      'انحلال دم شديد، تخثر غير كامل، لبنية شديدة (حسب الفحص)، عينة غير معنونة، حجم غير كافٍ.',
      'Gross hemolysis, incomplete clotting, severe lipemia (test dependent), unlabeled specimen, insufficient volume.',
    ),
    testIds: ['glucose', 'creat', 'alt', 'lipid', 'hbsag', 'tsh', 'psa'],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'plasma',
    name: Bi('البلازما', 'Plasma'),
    icon: 'drop',
    container: Bi(
      'أنبوب بمانع تخثر: هيبارين (أخضر)، EDTA (بنفسجي)، سيترات (أزرق فاتح)، أو فلوريد (رمادي).',
      'Tube with an anticoagulant: heparin (green), EDTA (lavender), citrate (light blue) or fluoride (gray).',
    ),
    method: Bi(
      'سحب وريدي، خلط بالقلب اللطيف فوراً ثم الطرد المركزي لفصل البلازما.',
      'Venous collection, immediate gentle inversion, then centrifugation to separate plasma.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'تُفصل البلازما بسرعة. عينات التخثر تُعالج وفق إجراءات المختبر (قد تُطلب بلازما فقيرة بالصفيحات).',
      'Separate plasma promptly. Coagulation samples follow the laboratory procedure (platelet-poor plasma may be required).',
    ),
    storage: Bi(
      'يحدده الفحص؛ بلازما التخثر لها حدود زمنية صارمة.',
      'Test dependent; coagulation plasma has strict time limits.',
    ),
    stability: _labSpecific,
    rejection: Bi(
      'تخثر في الأنبوب، أنبوب مملوء جزئياً (خاصة السيترات)، مانع تخثر خاطئ، انحلال دم.',
      'Clot in the tube, under-filled tube (especially citrate), wrong anticoagulant, hemolysis.',
    ),
    testIds: ['pt', 'aptt', 'fib', 'ddimer', 'hbvdna', 'troponin'],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'urine',
    name: Bi('البول', 'Urine'),
    icon: 'water',
    container: Bi(
      'حاوية نظيفة جافة لتحليل البول، وحاوية معقمة للزرع، وحاوية ٢٤ ساعة للعينات الموقوتة.',
      'Clean dry container for urinalysis, sterile container for culture, and a 24-hour container for timed collections.',
    ),
    method: Bi(
      'عينة منتصف التدفق بعد تنظيف المنطقة؛ العينة الصباحية الأولى مفضلة لكثير من الفحوص. للمجموعة ٢٤ ساعة يُهمل أول بول صباحي ثم يُجمع كل البول لمدة ٢٤ ساعة.',
      'Mid-stream clean-catch after cleaning the area; first morning urine is preferred for many tests. For a 24-hour collection discard the first morning void, then collect all urine for 24 hours.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'يُسلَّم للمختبر بسرعة (عادةً خلال ساعتين) أو يُبرَّد أو يُستخدم حافظ معتمد.',
      'Deliver promptly (commonly within 2 hours) or refrigerate / use a validated preservative.',
    ),
    storage: Bi(
      'بالتبريد 2–8 °م إذا تأخر التحليل ما لم يتعارض مع الفحص.',
      'Refrigerate (2–8 °C) if analysis is delayed unless this conflicts with the test.',
    ),
    stability: Bi(
      'تتدهور الخلايا والأسطوانات والجراثيم بسرعة في البول غير المحفوظ.',
      'Cells, casts and bacteria deteriorate or multiply quickly in unpreserved urine.',
    ),
    rejection: Bi(
      'حاوية غير معنونة، عينة قديمة غير محفوظة، تلوث ظاهر، حاوية غير معقمة للزرع.',
      'Unlabeled container, old unpreserved specimen, obvious contamination, non-sterile container for culture.',
    ),
    testIds: ['ua', 'acr', 'urinecx'],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'stool',
    name: Bi('البراز', 'Stool'),
    icon: 'stool',
    container: Bi(
      'حاوية نظيفة محكمة الإغلاق، أو حاوية بحافظ (فورمالين أو PVA) لفحص الطفيليات.',
      'Clean leak-proof container, or a container with preservative (formalin or PVA) for parasite examination.',
    ),
    method: Bi(
      'جمع عينة دون تلوثها بالبول أو الماء، مع تعليم تاريخ ووقت الجمع. قد تُطلب عدة عينات في أيام مختلفة.',
      'Collect without contamination by urine or water and record date and time. Several specimens on different days may be requested.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'البراز السائل غير المحفوظ يُفحص بسرعة (للأطوار المتحركة)، والمشكل خلال فترة قصيرة؛ استخدم الحافظ عند التأخير.',
      'Unpreserved liquid stool should be examined promptly (motile trophozoites) and formed stool within a short period; use preservative when delayed.',
    ),
    storage: Bi(
      'حسب الفحص: التبريد للزرع، والحافظ للطفيليات.',
      'Test dependent: refrigeration for culture, preservative for parasites.',
    ),
    stability: _labSpecific,
    rejection: Bi(
      'تلوث ببول أو مواد أخرى، حاوية متسربة، غير معنونة، عينة جافة قديمة.',
      'Contamination with urine or other material, leaking container, unlabeled, dried old specimen.',
    ),
    testIds: ['stoolop', 'fobt'],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'sputum',
    name: Bi('البلغم', 'Sputum'),
    icon: 'lungs',
    container: Bi(
      'حاوية معقمة واسعة الفوهة بغطاء ملولب.',
      'Sterile wide-mouth screw-cap container.',
    ),
    method: Bi(
      'بعد غسل الفم بالماء، يُخرَج السعال العميق (وليس اللعاب)، ويُفضّل العينة الصباحية؛ يُشرف على الجمع عند الحاجة.',
      'After rinsing the mouth with water, collect a deep-cough specimen (not saliva), preferably in the morning; supervise collection when needed.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'نقل سريع للمختبر؛ عند التأخير يُبرَّد.',
      'Prompt transport to the laboratory; refrigerate if delayed.',
    ),
    storage: Bi('بالتبريد 2–8 °م عند التأخير.', 'Refrigerate (2–8 °C) if delayed.'),
    stability: _labSpecific,
    rejection: Bi(
      'عينة لعاب بشكل رئيسي، حاوية متسربة أو غير معنونة، حجم غير كافٍ.',
      'Specimen that is mainly saliva, leaking or unlabeled container, insufficient volume.',
    ),
    testIds: ['afb', 'gram'],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'csf',
    name: Bi('السائل الدماغي الشوكي', 'Cerebrospinal fluid (CSF)'),
    icon: 'brain',
    container: Bi(
      'أنابيب معقمة مرقمة بالتسلسل.',
      'Sterile tubes numbered in sequence.',
    ),
    method: Bi(
      'يجمعها الطبيب عبر البزل القطني. ترتيب الأنابيب وتخصيصها (كيمياء، أحياء دقيقة، عدّ الخلايا) يحدده بروتوكول المختبر.',
      'Collected by a clinician via lumbar puncture. Tube order and allocation (chemistry, microbiology, cell count) is set by the laboratory protocol.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'عينة عاجلة لا تتكرر: تُسلَّم فوراً. لا تُبرَّد عينة الزرع الجرثومي لأن بعض الجراثيم حساسة للبرودة.',
      'Irreplaceable urgent specimen: deliver immediately. Do not refrigerate the bacterial culture tube because some organisms are cold-sensitive.',
    ),
    storage: Bi('لا يُخزَّن عادةً؛ يُعالج فوراً.', 'Not normally stored; process immediately.'),
    stability: Bi(
      'تتحلل الخلايا بسرعة؛ يُجرى عدّ الخلايا بأسرع وقت.',
      'Cells degrade quickly; perform cell counts as soon as possible.',
    ),
    rejection: Bi(
      'أنبوب غير معنون أو غير مرقم، تأخير مفرط، حجم غير كافٍ للفحص المطلوب.',
      'Unlabeled or unnumbered tube, excessive delay, insufficient volume for the requested test.',
    ),
    testIds: ['gram'],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'swab',
    name: Bi('المسحات', 'Swabs'),
    icon: 'swab',
    container: Bi(
      'مسحة بوسط نقل مناسب (جرثومي، فيروسي VTM أو غيره حسب الفحص).',
      'Swab in the appropriate transport medium (bacterial, viral transport medium or other, per test).',
    ),
    method: Bi(
      'تُؤخذ من الموضع المطلوب (حلق، أنف بلعومي، جرح...) باستخدام المسحة المحددة؛ تُسجَّل الجهة التشريحية.',
      'Collected from the requested site (throat, nasopharynx, wound...) with the specified swab; record the anatomical site.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'ضمن وسط النقل وبالحرارة التي يحددها الفحص (غالباً التبريد للفيروسات).',
      'In the transport medium at the temperature specified by the test (often refrigerated for viruses).',
    ),
    storage: _labSpecific,
    stability: _labSpecific,
    rejection: Bi(
      'مسحة جافة بلا وسط عندما يلزم الوسط، وسط منتهي الصلاحية، غير معنونة، نوع مسحة خاطئ.',
      'Dry swab when a medium is required, expired medium, unlabeled, wrong swab type.',
    ),
    testIds: ['sarscov2'],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'tissue',
    name: Bi('الأنسجة', 'Tissue'),
    icon: 'tissue',
    container: Bi(
      'فورمالين محايد مخفف 10٪ للتشريح المرضي (بحجم مناسب)، أو حاوية معقمة مع قليل من المحلول الملحي للزرع.',
      'Neutral buffered formalin 10% for histopathology (adequate volume), or a sterile container with a little saline for culture.',
    ),
    method: Bi(
      'يأخذها الطبيب بإجراء جراحي أو خزعة. يجب عدم وضع عينة الزرع في الفورمالين.',
      'Obtained by a clinician through surgery or biopsy. A culture specimen must not be placed in formalin.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'بسرعة مع طلب فحص مفصل وبيانات سريرية.',
      'Promptly with a detailed request and clinical information.',
    ),
    storage: _labSpecific,
    stability: _labSpecific,
    rejection: Bi(
      'عينة غير معنونة، عدم تطابق الاسم مع الطلب، حافظ خاطئ.',
      'Unlabeled specimen, name mismatch with the request, wrong fixative.',
    ),
    testIds: [],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'body_fluid',
    name: Bi('سوائل الجسم', 'Body fluids'),
    icon: 'fluid',
    container: Bi(
      'أنابيب أو حاويات حسب الفحص: EDTA لعدّ الخلايا، معقمة للزرع، وأخرى للكيمياء.',
      'Tubes or containers per test: EDTA for cell counts, sterile for culture, others for chemistry.',
    ),
    method: Bi(
      'يجمعها الطبيب بالبزل (جنبي، بريتوني، مفصلي، تأموري). تُوزَّع العينة على الأنابيب وفق بروتوكول المختبر.',
      'Collected by a clinician by aspiration (pleural, peritoneal, synovial, pericardial). The specimen is divided among tubes per laboratory protocol.',
    ),
    volume: _labSpecific,
    transport: Bi('بسرعة إلى المختبر.', 'Prompt delivery to the laboratory.'),
    storage: _labSpecific,
    stability: Bi(
      'تتحلل الخلايا بسرعة؛ تُجرى العدّات سريعاً.',
      'Cells degrade quickly; perform counts promptly.',
    ),
    rejection: Bi(
      'غير معنونة أو غير محددة الموضع، تخثر في أنبوب العدّ، حاوية خاطئة.',
      'Unlabeled or unspecified site, clot in the cell-count tube, wrong container.',
    ),
    testIds: ['gram'],
    sourceIds: _src,
  ),
  SpecimenType(
    id: 'specialized',
    name: Bi('عينات متخصصة', 'Specialized specimens'),
    icon: 'special',
    container: Bi(
      'تختلف: حاوية واسعة الفوهة معقمة للسائل المنوي، محقنة مهيَّرنة لغازات الدم الشرياني، أجهزة جمع العرق...',
      'Varies: sterile wide-mouth container for semen, heparinised syringe for arterial blood gases, sweat collection devices...',
    ),
    method: Bi(
      'السائل المنوي: امتناع عن القذف لمدة 2–7 أيام ثم جمع بالاستمناء في حاوية معقمة. الغازات الشريانية: تؤخذ بوخز شرياني على يد مدرَّب. العرق: يحفَّز بالإيونتوفوريسيس (بيلوكاربين).',
      'Semen: abstinence of 2–7 days then collection by masturbation into a sterile container. Arterial gases: arterial puncture by a trained clinician. Sweat: pilocarpine iontophoresis stimulation.',
    ),
    volume: _labSpecific,
    transport: Bi(
      'السائل المنوي يُسلَّم خلال نحو ساعة بحرارة قريبة من حرارة الجسم. غازات الدم تُحلَّل بسرعة (وتُبرَّد في حالات التأخير وفق السياسة).',
      'Semen is delivered within about one hour at near body temperature. Blood gases are analysed rapidly (and cooled when delayed per policy).',
    ),
    storage: _labSpecific,
    stability: _labSpecific,
    rejection: Bi(
      'فقاعات هواء في عينة الغازات، سائل منوي غير مكتمل أو مبرَّد، حاوية خاطئة أو غير معنونة.',
      'Air bubbles in a gas sample, incomplete or chilled semen, wrong or unlabeled container.',
    ),
    testIds: ['semen', 'abg', 'sweat'],
    sourceIds: ['who_semen', 'mayo', 'arup'],
  ),
];
