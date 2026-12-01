import '../../core/utils/bi.dart';
import '../../domain/entities/entities.dart';

/// The 15 laboratory departments (test counts are derived from the tests).
const List<Department> seedDepartments = [
  Department(
    id: 'hematology',
    name: Bi('أمراض الدم', 'Hematology'),
    description: Bi(
      'دراسة خلايا الدم (الحمراء والبيضاء والصفائح) واضطراباتها، وتشمل تعداد الدم الكامل والشبكيات وسرعة الترسيب ومسحة الدم.',
      'Study of blood cells (red cells, white cells, platelets) and their disorders, including CBC, reticulocytes, ESR and the blood film.',
    ),
    icon: 'bloodtype',
    specimenIds: ['whole_blood'],
    tubeIds: ['lavender', 'black', 'esr'],
  ),
  Department(
    id: 'chemistry',
    name: Bi('الكيمياء السريرية', 'Clinical Chemistry'),
    description: Bi(
      'قياس المواد الكيميائية في الدم وسوائل الجسم مثل الجلوكوز والإلكتروليتات ووظائف الكلى والكبد والدهون.',
      'Measurement of chemical substances in blood and body fluids such as glucose, electrolytes, kidney and liver function and lipids.',
    ),
    icon: 'science',
    specimenIds: ['serum', 'plasma', 'whole_blood'],
    tubeIds: ['gold', 'red', 'green', 'light_green', 'gray'],
  ),
  Department(
    id: 'immunology',
    name: Bi('المناعة السريرية', 'Clinical Immunology'),
    description: Bi(
      'فحوصات الاستجابة المناعية والأمراض المناعية الذاتية والالتهاب.',
      'Tests of the immune response, autoimmune disease and inflammation.',
    ),
    icon: 'shield',
    specimenIds: ['serum'],
    tubeIds: ['gold', 'red'],
  ),
  Department(
    id: 'serology',
    name: Bi('المصلية', 'Serology'),
    description: Bi(
      'كشف الأضداد والمستضدات في المصل لتقصي العدوى مثل التهاب الكبد والإيدز والزهري.',
      'Detection of antibodies and antigens in serum for infections such as hepatitis, HIV and syphilis.',
    ),
    icon: 'vaccines',
    specimenIds: ['serum', 'plasma'],
    tubeIds: ['gold', 'red'],
  ),
  Department(
    id: 'microbiology',
    name: Bi('الأحياء الدقيقة', 'Microbiology'),
    description: Bi(
      'زرع وتحديد الجراثيم وفحوصات الحساسية للمضادات الحيوية، والتلوين المجهري.',
      'Culture and identification of bacteria, antimicrobial susceptibility testing and microscopic staining.',
    ),
    icon: 'biotech',
    specimenIds: ['whole_blood', 'urine', 'sputum', 'csf', 'swab', 'body_fluid', 'tissue'],
    tubeIds: ['culture', 'yellow'],
  ),
  Department(
    id: 'parasitology',
    name: Bi('الطفيليات', 'Parasitology'),
    description: Bi(
      'كشف الطفيليات المعوية والدموية مثل الأميبا والجيارديا والملاريا.',
      'Detection of intestinal and blood parasites such as amoeba, Giardia and malaria.',
    ),
    icon: 'bug',
    specimenIds: ['stool', 'whole_blood'],
    tubeIds: ['lavender'],
  ),
  Department(
    id: 'urinalysis',
    name: Bi('تحليل البول', 'Urinalysis'),
    description: Bi(
      'الفحص الفيزيائي والكيميائي والمجهري للبول.',
      'Physical, chemical and microscopic examination of urine.',
    ),
    icon: 'water',
    specimenIds: ['urine'],
    tubeIds: [],
  ),
  Department(
    id: 'microscopy',
    name: Bi('المجهرية السريرية', 'Clinical Microscopy'),
    description: Bi(
      'الفحص المجهري للبراز والسائل المنوي وسوائل الجسم.',
      'Microscopic examination of stool, semen and body fluids.',
    ),
    icon: 'zoom',
    specimenIds: ['stool', 'specialized', 'body_fluid'],
    tubeIds: [],
  ),
  Department(
    id: 'coagulation',
    name: Bi('التخثر', 'Coagulation'),
    description: Bi(
      'تقييم آلية الإرقاء والتخثر ومراقبة العلاج بمضادات التخثر.',
      'Evaluation of hemostasis and coagulation and monitoring of anticoagulant therapy.',
    ),
    icon: 'healing',
    specimenIds: ['plasma', 'whole_blood'],
    tubeIds: ['light_blue'],
  ),
  Department(
    id: 'endocrinology',
    name: Bi('الغدد الصماء', 'Endocrinology'),
    description: Bi(
      'فحوصات الغدة الدرقية والفيتامينات والتمثيل الغذائي والهرمونات الأيضية.',
      'Thyroid, vitamin and metabolic-hormone testing.',
    ),
    icon: 'monitor',
    specimenIds: ['serum', 'plasma'],
    tubeIds: ['gold', 'red'],
  ),
  Department(
    id: 'hormones',
    name: Bi('الهرمونات', 'Hormones'),
    description: Bi(
      'قياس الهرمونات الستيرويدية والتناسلية والحمل.',
      'Measurement of steroid, reproductive and pregnancy hormones.',
    ),
    icon: 'hub',
    specimenIds: ['serum'],
    tubeIds: ['gold', 'red', 'lavender'],
  ),
  Department(
    id: 'tumor_markers',
    name: Bi('واسمات الأورام', 'Tumor Markers'),
    description: Bi(
      'واسمات مصلية تُستخدم في المتابعة والفرز المساعد، وليست تشخيصية بمفردها.',
      'Serum markers used for monitoring and adjunct assessment; not diagnostic on their own.',
    ),
    icon: 'track',
    specimenIds: ['serum'],
    tubeIds: ['gold', 'red'],
  ),
  Department(
    id: 'molecular',
    name: Bi('التشخيص الجزيئي', 'Molecular Diagnostics'),
    description: Bi(
      'كشف الأحماض النووية للفيروسات والطفرات الوراثية بتقنيات مثل PCR.',
      'Nucleic-acid detection of viruses and genetic variants using techniques such as PCR.',
    ),
    icon: 'tree',
    specimenIds: ['whole_blood', 'plasma', 'swab'],
    tubeIds: ['lavender', 'white'],
  ),
  Department(
    id: 'blood_bank',
    name: Bi('بنك الدم والنقل', 'Blood Bank and Transfusion Medicine'),
    description: Bi(
      'تحديد فصائل الدم والمطابقة وفحص الأضداد لضمان أمان نقل الدم.',
      'Blood grouping, compatibility testing and antibody screening to ensure transfusion safety.',
    ),
    icon: 'donate',
    specimenIds: ['whole_blood'],
    tubeIds: ['pink', 'lavender', 'red'],
  ),
  Department(
    id: 'special',
    name: Bi('الفحوصات المخبرية الخاصة', 'Special Laboratory Tests'),
    description: Bi(
      'فحوصات متخصصة مثل غازات الدم الشرياني وعرق الكلوريد والمعادن النزرة ومراقبة الأدوية.',
      'Specialised tests such as arterial blood gases, sweat chloride, trace metals and therapeutic drug monitoring.',
    ),
    icon: 'star',
    specimenIds: ['whole_blood', 'serum', 'specialized'],
    tubeIds: ['royal_blue', 'tan', 'special', 'gray'],
  ),
];
