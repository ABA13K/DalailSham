/// One heading and the paragraph under it on an information page.
class InfoSection {
  const InfoSection(this.title, this.body);

  final String title;
  final String body;
}

/// The words of the app's information pages, in both languages the app speaks.
abstract final class AppInfoTexts {
  static const lastUpdated = '28/11/2026';

  static const address =
      'سوريا، دمشق، مشروع دمر، سوق الشام المركزي';
  static const addressEn =
      'Syria, Damascus, Project Dummar, Al-Sham Central Market';
  static const phone = '+963 998 996 560';
  static const email = 'info@dalildimashq.com';
  static const mapUrl = 'https://maps.app.goo.gl/h4GSDyw4HQQDrUux8';

  static const aboutAr = <InfoSection>[
    InfoSection(
      'دليل دمشق',
      'دليل على الموقع والتطبيق يساعدك على الوصول إلى مطاعم دمشق ومقاهيها '
          'ومتاجرها وخدماتها. يرتّب الأماكن حسب الفئات والمناطق، ويتيح البحث '
          'والتقييمات والصور والقوائم وساعات العمل ووسائل التواصل، وإذا اخترت '
          'مشاركة موقعك يعرض الأقرب إليك أولاً.',
    ),
    InfoSection(
      'لأصحاب الأماكن',
      'يقدّم صاحب المطعم أو المتجر أو الخدمة طلب انضمام، وبعد المراجعة تظهر '
          'صفحة مكانه في الدليل بما ينشره من وصف وصور ومنتجات.',
    ),
  ];

  static const aboutEn = <InfoSection>[
    InfoSection(
      'Dalil Dimashq',
      'A guide on the web and in the app that helps you reach the restaurants, '
          'cafés, shops and services of Damascus. It sorts places by category '
          'and region and offers search, reviews, photos, menus, opening hours '
          'and contact details; if you choose to share your location it puts the '
          'nearest places first.',
    ),
    InfoSection(
      'For place owners',
      'A restaurant, shop or service owner sends a join request, and once it is '
          'reviewed their place appears in the guide with the description, '
          'photos and products they publish.',
    ),
  ];

  static const privacyAr = <InfoSection>[
    InfoSection(
      'من نحن',
      'منصة لعرض مطاعم ومقاهي ومتاجر وخدمات دمشق بالعربية والإنجليزية، وتشمل '
          'التصفح والبحث والتقييمات والمفضلة والإشعارات وترتيب الأماكن القريبة.',
    ),
    InfoSection(
      'ما يُجمع',
      'عند إنشاء حساب: الاسم، البريد، الموبايل، كلمة المرور المشفّرة، صورة '
          'الحساب، الجنس، العنوان، معلومات العمل، ولغة الواجهة. وإذا فعّلت '
          'الموقع: إحداثيات جهازك لترتيب الأماكن القريبة، والموقع اختياري '
          'ويمكن إخفاء المسافة أو رفض الإذن. وإذا فعّلت الإشعارات: رمز الجهاز. '
          'ويُحفظ أيضاً ما ترسله مثل التقييمات والمفضلة وطلبات انضمام الشركاء.',
    ),
    InfoSection(
      'بيانات الشركاء',
      'بيانات الأماكن التي ينشرها الشركاء — كالاسم والوصف والصور وساعات العمل '
          'والأسعار ووسائل التواصل — تظهر في الصفحات العامة.',
    ),
    InfoSection(
      'الاستخدام',
      'تشغيل الحساب وتسجيل الدخول، عرض الدليل والبحث والأماكن القريبة، إرسال '
          'الإشعارات المطلوبة، مراجعة طلبات الشركاء والمحتوى، حماية الخدمة من '
          'إساءة الاستخدام، وتحسين التجربة. لا تُباع البيانات الشخصية.',
    ),
    InfoSection(
      'المشاركة',
      'التقييمات تظهر للزوار، وبيانات المكان التي ينشرها الشريك تظهر علناً. قد '
          'تُعالج البيانات عبر مزودي استضافة وتقنية بالقدر اللازم، أو تُشارك إذا '
          'طلبتها جهة مختصة قانوناً. لا يُرسل رقم الموبايل أو البريد إلى أصحاب '
          'الأماكن؛ التواصل يتم فقط إذا اخترت أنت وسائلهم المنشورة.',
    ),
    InfoSection(
      'الجلسة واللغة',
      'تُستخدم جلسة المتصفح لتذكّر اللغة والموقع المشارَك وإبقاء تسجيل الدخول، '
          'وليست لتتبعك إعلانياً عبر مواقع أخرى.',
    ),
    InfoSection(
      'الاحتفاظ والحذف',
      'تُحفظ بيانات الحساب ما دام الحساب موجوداً. يمكن طلب حذف الحساب من '
          'التطبيق إن توفرت الإمكانية أو بمراسلة الدليل. قد يُحتفظ بالحد الأدنى '
          'لالتزام قانوني أو نزاع، وقد يبقى التقييم المنشور دون ربطه باسمك أو '
          'يُحذف بحسب أدوات الخدمة.',
    ),
    InfoSection(
      'الأمان',
      'إجراءات معقولة مثل تشفير كلمة المرور وتقييد الوصول، لكن لا يوجد نقل أو '
          'تخزين آمن بالكامل؛ استخدم كلمة مرور قوية.',
    ),
    InfoSection(
      'الأطفال',
      'الدليل ليس لإنشاء حسابات لمن دون 16 عاماً، ويمكن إغلاق حساب طفل وحذف '
          'بياناته دون موافقة ولي الأمر.',
    ),
    InfoSection(
      'التحديثات والتواصل',
      'قد تُحدّث السياسة ويظهر تاريخ آخر تحديث أعلى الصفحة، والاستمرار في '
          'الاستخدام يعني الاطلاع على النسخة الجديدة. لطلب الوصول إلى بياناتك أو '
          'تصحيحها أو حذفها أو لأي سؤال خصوصية: info@dalildimashq.com.',
    ),
  ];

  static const privacyEn = <InfoSection>[
    InfoSection(
      'Who we are',
      'A platform that presents the restaurants, cafés, shops and services of '
          'Damascus in Arabic and English, covering browsing, search, reviews, '
          'favourites, notifications and ordering nearby places.',
    ),
    InfoSection(
      'What is collected',
      'When you create an account: name, email, mobile, encrypted password, '
          'profile picture, gender, address, business information and interface '
          'language. If you enable location: your device coordinates to order '
          'nearby places; location is optional and you can hide distances or '
          'refuse permission. If you enable notifications: the device token. '
          'What you send is also stored, such as reviews, favourites and partner '
          'join requests.',
    ),
    InfoSection(
      'Partner data',
      'The place data partners publish — name, description, photos, opening '
          'hours, prices and contacts — appears on public pages.',
    ),
    InfoSection(
      'How it is used',
      'Running accounts and signing in, showing the guide, search and nearby '
          'places, sending the notifications you asked for, reviewing partner '
          'requests and content, protecting the service from abuse, and '
          'improving the experience. Personal data is not sold.',
    ),
    InfoSection(
      'Sharing',
      'Reviews are public, and the place data a partner publishes is public. '
          'Data may be processed by hosting and technology providers as needed, '
          'or shared when a competent authority lawfully asks for it. Your '
          'mobile or email is never sent to place owners; contact happens only '
          'when you choose their published contact lines.',
    ),
    InfoSection(
      'Session and language',
      'The browser session is used to remember the language and the location '
          'you shared and to keep you signed in; it is not used to track you '
          'advertising-wise across other sites.',
    ),
    InfoSection(
      'Retention and deletion',
      'Account data is kept while the account exists. You can request deletion '
          'from the app where available or by writing to the guide. A legal '
          'obligation or dispute may keep the minimum needed, and a published '
          'review may remain without your name or be removed through the '
          'service tools.',
    ),
    InfoSection(
      'Security',
      'Reasonable measures such as password hashing and restricted access are '
          'used, but no transfer or storage is completely secure; use a strong '
          'password.',
    ),
    InfoSection(
      'Children',
      'The guide is not for creating accounts for anyone under 16; a child’s '
          'account can be closed and its data deleted without a guardian’s '
          'consent.',
    ),
    InfoSection(
      'Updates and contact',
      'The policy may be updated and the last-updated date appears at the top '
          'of the page; continuing to use the service means accepting the new '
          'version. To access, correct or delete your data, or for any privacy '
          'question: info@dalildimashq.com.',
    ),
  ];

  static const termsAr = <InfoSection>[
    InfoSection(
      'الخدمة',
      'دليل دمشق يساعد على إيجاد المطاعم والمقاهي والمتاجر والخدمات في دمشق عبر '
          'البحث والفئات والمناطق والتقييمات والقوائم والقصص. معلومات الأماكن '
          'يقدّمها أصحابها أو تُعرض في الدليل، وقد تتغير ساعات العمل أو الأسعار '
          'أو التوفر دون إشعار مسبق. الاستمرار في الاستخدام يعني الموافقة على '
          'الشروط، وسياسة الخصوصية تُقرأ معها.',
    ),
    InfoSection(
      'الحساب',
      'أنت مسؤول عن صحة بيانات حسابك والحفاظ على كلمة المرور، ولا تنشئ حساباً '
          'باسم شخص آخر. يمكن تعليق الحساب أو إغلاقه عند مخالفة الشروط أو '
          'الإضرار بالخدمة أو المستخدمين.',
    ),
    InfoSection(
      'الاستخدام المقبول',
      'استخدم الدليل لأغراض مشروعة. يُمنع نشر محتوى مسيء أو مضلل أو مخالف '
          'للقانون، أو محاولة اختراق الخدمة، أو جمع بيانات المستخدمين دون إذن، '
          'أو انتحال صفة مكان أو شخص.',
    ),
    InfoSection(
      'التقييمات والمحتوى',
      'أنت صاحب تقييمك، وتمنح دليل دمشق حقاً غير حصري لعرضه داخل الخدمة. اكتب '
          'عن تجربة حقيقية دون إهانات أو معلومات خاصة بالآخرين. يمكن إخفاء أو '
          'حذف أي محتوى مخالف.',
    ),
    InfoSection(
      'الشركاء وأصحاب الأماكن',
      'إرسال طلب الانضمام لا يعني قبوله تلقائياً؛ تتم مراجعته قبل تحويل الحساب '
          'إلى شريك. الشريك مسؤول عن دقة اسم المكان ووصفه وصوره وأسعاره وساعات '
          'عمله ووسائل تواصله وعن امتلاكه حق استخدام ما ينشره. يمكن تعديل صفحة '
          'مكان أو إيقافها إذا كانت معلوماتها مضللة أو مخالفة.',
    ),
    InfoSection(
      'الموقع والأماكن القريبة',
      'ترتيب الأماكن القريبة يعتمد على موقع الجهاز وقد تختلف المسافة قليلاً، '
          'ورفض مشاركة الموقع لا يقيّد باقي الدليل.',
    ),
    InfoSection(
      'الملكية',
      'اسم دليل دمشق وشعاره وتصميم الموقع والتطبيق خاصة بالخدمة، ولا يجوز نسخ '
          'الدليل كاملاً أو إعادة نشره تجارياً دون إذن.',
    ),
    InfoSection(
      'الإعلانات',
      'قد تظهر إعلانات داخل الدليل، وظهور الإعلان لا يعني تزكية كاملة للمعلن '
          'إلا إذا وُضح ذلك.',
    ),
    InfoSection(
      'حدود المسؤولية',
      'الدليل يساعد على العثور على الأماكن ولا يضمن جودة ما يقدّمه المكان ولا '
          'دقة كل معلومة في كل وقت. الطلب والدفع والزيارة تتم بينك وبين المكان '
          'مباشرة. وبالقدر الذي يسمح به القانون، لا يتحمل الدليل خسارة غير مباشرة '
          'ناتجة عن استخدام الدليل أو تعذر الوصول إليه أو الاعتماد على معلومة في '
          'صفحة مكان.',
    ),
    InfoSection(
      'التعديل وإيقاف الخدمة',
      'يمكن تحديث الشروط أو إيقاف جزء من الخدمة للصيانة أو التطوير، ويظهر تاريخ '
          'آخر تحديث أعلى الصفحة.',
    ),
    InfoSection(
      'القانون والاختصاص والتواصل',
      'تخضع الشروط لقوانين الجمهورية العربية السورية، وتختص محاكم دمشق بالنظر '
          'في النزاعات الناشئة عنها ما لم يوجب القانون خلاف ذلك. لأي استفسار عن '
          'الشروط: info@dalildimashq.com.',
    ),
  ];

  static const termsEn = <InfoSection>[
    InfoSection(
      'The service',
      'Dalil Dimashq helps you find the restaurants, cafés, shops and services of '
          'Damascus through search, categories, regions, reviews, menus and '
          'stories. Place information is supplied by its owners or shown in the '
          'guide, and opening hours, prices or availability may change without '
          'notice. Continuing to use the service means accepting these terms, '
          'read together with the privacy policy.',
    ),
    InfoSection(
      'Your account',
      'You are responsible for the accuracy of your account data and for keeping '
          'your password safe, and you do not open an account in someone else’s '
          'name. An account may be suspended or closed for breaking these terms '
          'or harming the service or its users.',
    ),
    InfoSection(
      'Acceptable use',
      'Use the guide for lawful purposes. Publishing offensive, misleading or '
          'unlawful content, trying to break into the service, collecting user '
          'data without permission, or impersonating a place or a person is not '
          'allowed.',
    ),
    InfoSection(
      'Reviews and content',
      'Your review is yours, and you grant Dalil Dimashq a non-exclusive right to '
          'show it inside the service. Write about a real experience without '
          'insults or other people’s private information. Content that breaks '
          'these terms may be hidden or removed.',
    ),
    InfoSection(
      'Partners and place owners',
      'Sending a join request does not accept it automatically; it is reviewed '
          'before the account becomes a partner. A partner is responsible for the '
          'accuracy of the place name, description, photos, prices, opening hours '
          'and contacts, and for holding the right to use what they publish. A '
          'place page may be edited or stopped if its information is misleading '
          'or unlawful.',
    ),
    InfoSection(
      'Location and nearby places',
      'Ordering nearby places relies on the device location and distances may '
          'differ slightly; refusing to share your location does not restrict the '
          'rest of the guide.',
    ),
    InfoSection(
      'Ownership',
      'The Dalil Dimashq name, logo and the design of the site and app belong to '
          'the service; copying the whole guide or republishing it commercially '
          'without permission is not allowed.',
    ),
    InfoSection(
      'Advertising',
      'Ads may appear inside the guide, and an ad appearing does not mean a full '
          'endorsement of the advertiser unless that is made clear.',
    ),
    InfoSection(
      'Limits of responsibility',
      'The guide helps you find places and does not guarantee the quality of what '
          'a place offers or the accuracy of every piece of information at all '
          'times. Ordering, payment and visits happen directly between you and '
          'the place. To the extent the law allows, the guide is not liable for '
          'indirect loss caused by using it, being unable to reach it, or relying '
          'on information on a place page.',
    ),
    InfoSection(
      'Changes and downtime',
      'These terms may be updated, and part of the service may be stopped for '
          'maintenance or development; the last-updated date appears at the top '
          'of the page.',
    ),
    InfoSection(
      'Law, jurisdiction and contact',
      'These terms are governed by the laws of the Syrian Arab Republic, and the '
          'courts of Damascus hear disputes arising from them unless the law '
          'requires otherwise. For any question about the terms: '
          'info@dalildimashq.com.',
    ),
  ];
}
