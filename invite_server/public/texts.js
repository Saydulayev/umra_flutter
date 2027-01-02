// Тексты страницы на языках приложения. Язык берётся из настроек браузера;
// для проверки можно добавить к адресу ?lang=ar.
const TEXTS = {
  ru: {
    title: 'Umra Guide — путеводитель по умре и хаджу',
    heading: 'Вам советуют бесплатный путеводитель по\u00A0умре и\u00A0хаджу',
    copied: 'Кнопка ещё и скопирует приглашение. Оно пригодится, если вы захотите поделиться дальше.',
    privacy: 'Мы не спрашиваем имя и\u00A0телефон.',
    policy: 'Политика конфиденциальности',
    stores: 'Скачать приложение',
    shots: 'Как выглядит приложение',
    umra: 'Умра шаг за шагом',
    dua: 'Дуа: текст, транскрипция и звук',
    prayer: 'Время намаза в Мекке и Медине',
    apple: 'ru-ru',
  },
  en: {
    title: 'Umra Guide — a guide to Umrah and Hajj',
    heading: 'You’ve been recommended a free guide to Umrah and\u00A0Hajj',
    copied: 'The button also copies your invitation. You’ll need it if you want to share the app yourself.',
    privacy: 'We don’t ask for your name or phone number.',
    policy: 'Privacy Policy',
    stores: 'Download the app',
    shots: 'What the app looks like',
    umra: 'Umrah step by step',
    dua: 'Du’as with text, transliteration and audio',
    prayer: 'Prayer times in Mecca and Medina',
    apple: 'en-us',
  },
  de: {
    title: 'Umra Guide — Begleiter für Umrah und Hajj',
    heading: 'Ihnen wird ein kostenloser Begleiter für Umrah und\u00A0Hajj empfohlen',
    copied: 'Die Taste kopiert auch Ihre Einladung. Sie brauchen sie, wenn Sie die App selbst weiterempfehlen möchten.',
    privacy: 'Wir fragen weder nach Ihrem Namen noch nach Ihrer Telefonnummer.',
    policy: 'Datenschutzerklärung',
    stores: 'App herunterladen',
    shots: 'So sieht die App aus',
    umra: 'Umrah Schritt für Schritt',
    dua: 'Duas mit Text, Umschrift und Ton',
    prayer: 'Gebetszeiten in Mekka und Medina',
    apple: 'de-de',
  },
  fr: {
    title: 'Umra Guide — guide de la Omra et du Hajj',
    heading: 'On vous recommande un guide gratuit de la Omra et\u00A0du\u00A0Hajj',
    copied: 'Le bouton copie aussi votre invitation. Elle vous servira si vous souhaitez partager l’application à votre tour.',
    privacy: 'Nous ne demandons ni votre nom ni votre numéro de téléphone.',
    policy: 'Politique de confidentialité',
    stores: 'Télécharger l’application',
    shots: 'Aperçu de l’application',
    umra: 'La Omra étape par étape',
    dua: 'Douas : texte, translittération et audio',
    prayer: 'Horaires de prière à La Mecque et à Médine',
    apple: 'fr-fr',
  },
  tr: {
    title: 'Umra Guide — umre ve hac rehberi',
    heading: 'Size ücretsiz bir umre ve\u00A0hac rehberi tavsiye edildi',
    copied: 'Düğme davetinizi de kopyalar. Uygulamayı siz de paylaşmak isterseniz işinize yarar.',
    privacy: 'Adınızı ve telefon numaranızı sormuyoruz.',
    policy: 'Gizlilik Politikası',
    stores: 'Uygulamayı indir',
    shots: 'Uygulamanın görünümü',
    umra: 'Adım adım umre',
    dua: 'Dualar: metin, okunuş ve ses',
    prayer: 'Mekke ve Medine namaz vakitleri',
    apple: 'tr-tr',
  },
  id: {
    title: 'Umra Guide — panduan umrah dan haji',
    heading: 'Seseorang merekomendasikan panduan umrah dan\u00A0haji gratis untuk Anda',
    copied: 'Tombol ini juga menyalin undangan Anda. Undangan itu berguna jika Anda ingin ikut membagikan aplikasi.',
    privacy: 'Kami tidak meminta nama atau nomor telepon Anda.',
    policy: 'Kebijakan Privasi',
    stores: 'Unduh aplikasi',
    shots: 'Tampilan aplikasi',
    umra: 'Umrah langkah demi langkah',
    dua: 'Doa: teks, transliterasi, dan audio',
    prayer: 'Waktu shalat di Mekah dan Madinah',
    apple: 'id-id',
  },
  ar: {
    title: 'Umra Guide — دليل العمرة والحج',
    heading: 'أوصاك أحدهم بهذا الدليل المجاني للعمرة والحج',
    copied: 'ينسخ الزر الدعوة أيضًا. ستحتاج إليها إذا أردت مشاركة التطبيق مع غيرك.',
    privacy: 'لا نطلب اسمك ولا رقم هاتفك.',
    policy: 'سياسة الخصوصية',
    stores: 'تنزيل التطبيق',
    shots: 'شكل التطبيق',
    umra: 'العمرة خطوة بخطوة',
    dua: 'الأدعية بالنص والصوت',
    prayer: 'أوقات الصلاة في مكة والمدينة',
    apple: 'ar-ar',
  },
  ur: {
    title: 'Umra Guide — عمرہ اور حج کی رہنما ایپ',
    heading: 'آپ کو عمرہ اور حج کی مفت رہنما ایپ تجویز کی گئی ہے',
    copied: 'یہ بٹن دعوت بھی کاپی کر دیتا ہے۔ اگر آپ خود ایپ شیئر کرنا چاہیں تو یہ کام آئے گی۔',
    privacy: 'ہم آپ کا نام یا فون نمبر نہیں پوچھتے۔',
    policy: 'رازداری کی پالیسی',
    stores: 'ایپ ڈاؤن لوڈ کریں',
    shots: 'ایپ کیسی نظر آتی ہے',
    umra: 'عمرہ قدم بہ قدم',
    dua: 'دعائیں: متن اور آواز کے ساتھ',
    prayer: 'مکہ اور مدینہ میں نماز کے اوقات',
    // Кнопки App Store на урду у Apple нет.
    apple: 'en-us',
  },
};

const LANG = [new URLSearchParams(location.search).get('lang'), ...navigator.languages]
  // Старые телефоны называют индонезийский «in».
  .map((tag) => (tag ?? '').toLowerCase().split('-')[0].replace(/^in$/, 'id'))
  .find((lang) => Object.keys(TEXTS).includes(lang)) ?? 'en';

document.documentElement.lang = LANG;
document.documentElement.dir = ['ar', 'ur'].includes(LANG) ? 'rtl' : 'ltr';

/** Заполняет страницу. Вызывается сразу после разметки, до первого показа. */
function fillTexts() {
  const texts = TEXTS[LANG];
  document.title = texts.title;
  for (const element of document.querySelectorAll('[data-text]')) {
    element.textContent = texts[element.dataset.text];
  }
  for (const element of document.querySelectorAll('[data-label]')) {
    element.setAttribute('aria-label', texts[element.dataset.label]);
  }
  for (const image of document.querySelectorAll('[data-shot]')) {
    image.alt = texts[image.dataset.shot];
    image.src = `/img/${LANG}/${image.dataset.shot}.webp`;
  }
  // Официальные кнопки магазинов. Вид менять нельзя, поэтому берём их
  // прямо у Apple и Google.
  document.querySelector('.apple img').src =
    `https://toolbox.marketingtools.apple.com/api/v2/badges/download-on-the-app-store/black/${texts.apple}`;
  document.querySelector('.play img').src =
    `https://play.google.com/intl/en_us/badges/static/images/badges/${LANG}_badge_web_generic.png`;
}
