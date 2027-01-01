(function extendUiLabels(root) {
  'use strict';
  const i18n=root.NULLA_I18N;
  if(!i18n)throw new Error('NULLA_I18N must load before ui-labels.js');
  const keys=['assembly','formulaLabel','classLabel','bonding','enthalpy','dipole','stabilityLabel','spectrum','irStretch','stateLabel','compatibilityLabel','conditions','thermalTemp','explanation','exportGltf','exportUsda','exportXyz','diamond','nanotube','graphene','solvation','audioOn','audioOff','capture','alkali','alkalineEarth','transition','postTransition','metalloid','nonmetal','halogen','nobleGas','lanthanide','actinide'];
  const values={
    es:['ENSAMBLAJE','FÓRMULA','CLASE','ENLACES','ENTALPÍA','DIPOLO (μ)','ESTABILIDAD','ESPECTRO','ESTIRAMIENTO IR','ESTADO','COMPATIBILIDAD','CONDICIONES','TEMPERATURA (T):','NOTA EXPLICATIVA:','📱 COORD. GLTF',' FUENTE USDA','💾 EXPORTAR COORDENADAS .XYZ','💎 DIAMANTE','🧬 NANOTUBO','🧊 GRAFENO','💧 SOLVATACIÓN','🔊 AUDIO: ON','🔇 AUDIO: OFF','📸 CAPTURA HD','Alcalino','Alcalinotérreo','Transición','Postransición','Metaloide','No metal','Halógeno','Gas noble','Lantánido','Actínido'],
    en:['ASSEMBLY','FORMULA','CLASS','BONDING','ENTHALPY','DIPOLE (μ)','STABILITY','SPECTRUM','IR STRETCH','STATE','COMPATIBILITY','CONDITIONS','TEMPERATURE (T):','EXPLANATION NOTE:','📱 GLTF COORDS',' USDA SOURCE','💾 EXPORT .XYZ COORDINATES','💎 DIAMOND','🧬 NANOTUBE','🧊 GRAPHENE','💧 SOLVATION','🔊 AUDIO: ON','🔇 AUDIO: OFF','📸 HD CAPTURE','Alkali','Alkaline earth','Transition','Post-transition','Metalloid','Nonmetal','Halogen','Noble gas','Lanthanide','Actinide'],
    ja:['構造','化学式','分類','結合','エンタルピー','双極子 (μ)','安定性','スペクトル','IR伸縮','状態','適合性','条件','温度 (T):','説明:','📱 GLTF座標',' USDAソース','💾 .XYZ座標を書き出す','💎 ダイヤモンド','🧬 ナノチューブ','🧊 グラフェン','💧 溶媒和','🔊 音声: オン','🔇 音声: オフ','📸 HD撮影','アルカリ金属','アルカリ土類','遷移金属','ポスト遷移金属','半金属','非金属','ハロゲン','希ガス','ランタノイド','アクチノイド'],
    ru:['СТРУКТУРА','ФОРМУЛА','КЛАСС','СВЯЗИ','ЭНТАЛЬПИЯ','ДИПОЛЬ (μ)','СТАБИЛЬНОСТЬ','СПЕКТР','ИК-КОЛЕБАНИЕ','СОСТОЯНИЕ','СОВМЕСТИМОСТЬ','УСЛОВИЯ','ТЕМПЕРАТУРА (T):','ПОЯСНЕНИЕ:','📱 КООРД. GLTF',' ИСХОДНИК USDA','💾 ЭКСПОРТ КООРДИНАТ .XYZ','💎 АЛМАЗ','🧬 НАНОТРУБКА','🧊 ГРАФЕН','💧 СОЛЬВАТАЦИЯ','🔊 ЗВУК: ВКЛ','🔇 ЗВУК: ВЫКЛ','📸 СНИМОК HD','Щелочной','Щёлочноземельный','Переходный','Постпереходный','Металлоид','Неметалл','Галоген','Благородный газ','Лантаноид','Актиноид'],
    zh:['结构','化学式','类别','成键','焓','偶极矩 (μ)','稳定性','光谱','红外伸缩','状态','相容性','条件','温度 (T):','说明：','📱 GLTF坐标',' USDA源码','💾 导出 .XYZ 坐标','💎 金刚石','🧬 纳米管','🧊 石墨烯','💧 溶剂化','🔊 音频：开','🔇 音频：关','📸 高清截图','碱金属','碱土金属','过渡金属','后过渡金属','类金属','非金属','卤素','稀有气体','镧系','锕系'],
    fr:['ASSEMBLAGE','FORMULE','CLASSE','LIAISONS','ENTHALPIE','DIPÔLE (μ)','STABILITÉ','SPECTRE','ÉTIREMENT IR','ÉTAT','COMPATIBILITÉ','CONDITIONS','TEMPÉRATURE (T) :','NOTE EXPLICATIVE :','📱 COORD. GLTF',' SOURCE USDA','💾 EXPORTER LES COORD. .XYZ','💎 DIAMANT','🧬 NANOTUBE','🧊 GRAPHÈNE','💧 SOLVATATION','🔊 AUDIO : OUI','🔇 AUDIO : NON','📸 CAPTURE HD','Alcalin','Alcalino-terreux','Transition','Post-transition','Métalloïde','Non-métal','Halogène','Gaz noble','Lanthanide','Actinide'],
    it:['STRUTTURA','FORMULA','CLASSE','LEGAMI','ENTALPIA','DIPOLO (μ)','STABILITÀ','SPETTRO','STIRAMENTO IR','STATO','COMPATIBILITÀ','CONDIZIONI','TEMPERATURA (T):','NOTA ESPLICATIVA:','📱 COORD. GLTF',' SORGENTE USDA','💾 ESPORTA COORDINATE .XYZ','💎 DIAMANTE','🧬 NANOTUBO','🧊 GRAFENE','💧 SOLVATAZIONE','🔊 AUDIO: ON','🔇 AUDIO: OFF','📸 CATTURA HD','Alcalino','Alcalino-terroso','Transizione','Post-transizione','Metalloide','Non metallo','Alogeno','Gas nobile','Lantanide','Attinide'],
    de:['STRUKTUR','FORMEL','KLASSE','BINDUNGEN','ENTHALPIE','DIPOL (μ)','STABILITÄT','SPEKTRUM','IR-STRECKUNG','ZUSTAND','KOMPATIBILITÄT','BEDINGUNGEN','TEMPERATUR (T):','ERKLÄRUNG:','📱 GLTF-KOORD.',' USDA-QUELLE','💾 .XYZ-KOORD. EXPORTIEREN','💎 DIAMANT','🧬 NANORÖHRE','🧊 GRAPHEN','💧 SOLVATATION','🔊 AUDIO: AN','🔇 AUDIO: AUS','📸 HD-AUFNAHME','Alkalimetall','Erdalkalimetall','Übergangsmetall','Post-Übergang','Halbmetall','Nichtmetall','Halogen','Edelgas','Lanthanoid','Actinoid'],
    pt:['ESTRUTURA','FÓRMULA','CLASSE','LIGAÇÕES','ENTALPIA','DIPOLO (μ)','ESTABILIDADE','ESPECTRO','ESTIRAMENTO IR','ESTADO','COMPATIBILIDADE','CONDIÇÕES','TEMPERATURA (T):','NOTA EXPLICATIVA:','📱 COORD. GLTF',' FONTE USDA','💾 EXPORTAR COORDENADAS .XYZ','💎 DIAMANTE','🧬 NANOTUBO','🧊 GRAFENO','💧 SOLVATAÇÃO','🔊 ÁUDIO: ON','🔇 ÁUDIO: OFF','📸 CAPTURA HD','Alcalino','Alcalino-terroso','Transição','Pós-transição','Metaloide','Não metal','Halogênio','Gás nobre','Lantanídeo','Actinídeo'],
    ko:['구조','화학식','분류','결합','엔탈피','쌍극자 (μ)','안정성','스펙트럼','IR 신축','상태','호환성','조건','온도 (T):','설명:','📱 GLTF 좌표',' USDA 소스','💾 .XYZ 좌표 내보내기','💎 다이아몬드','🧬 나노튜브','🧊 그래핀','💧 용매화','🔊 오디오: 켬','🔇 오디오: 끔','📸 HD 캡처','알칼리 금속','알칼리 토금속','전이 금속','전이후 금속','준금속','비금속','할로젠','비활성 기체','란타넘족','악티늄족'],
    ar:['البنية','الصيغة','الفئة','الروابط','الإنثالبي','العزم ثنائي القطب (μ)','الاستقرار','الطيف','اهتزاز IR','الحالة','التوافق','الشروط','درجة الحرارة (T):','ملاحظة توضيحية:','📱 إحداثيات GLTF',' مصدر USDA','💾 تصدير إحداثيات .XYZ','💎 ألماس','🧬 أنبوب نانوي','🧊 غرافين','💧 إماهة','🔊 الصوت: تشغيل','🔇 الصوت: إيقاف','📸 التقاط HD','فلز قلوي','فلز قلوي ترابي','فلز انتقالي','ما بعد انتقالي','شبه فلز','لافلز','هالوجين','غاز نبيل','لانثانيد','أكتينيد']
  };
  for(const [locale,labels] of Object.entries(values)){
    if(labels.length!==keys.length)throw new Error(`UI label count mismatch for ${locale}`);
    Object.assign(i18n.messages[locale],Object.fromEntries(keys.map((key,index)=>[key,labels[index]])));
  }

  const onboardingCopy = {
    es:{quickStartTitle:'INICIO RÁPIDO',quickStart:'Elige un elemento en la tabla periódica o inicia el tutorial guiado. Los modos Básico, Laboratorio y Datos muestran herramientas progresivamente.'},
    en:{quickStartTitle:'QUICK START',quickStart:'Choose an element in the periodic table or start the guided tutorial. Basic, Laboratory and Data modes reveal tools progressively.'},
    ja:{quickStartTitle:'クイックスタート',quickStart:'周期表から元素を選ぶか、ガイド付きチュートリアルを開始します。基本・ラボ・データの各モードでツールが段階的に表示されます。'},
    ru:{quickStartTitle:'БЫСТРЫЙ СТАРТ',quickStart:'Выберите элемент в периодической таблице или запустите обучение. Режимы «Базовый», «Лаборатория» и «Данные» постепенно открывают инструменты.'},
    zh:{quickStartTitle:'快速开始',quickStart:'从元素周期表中选择元素，或启动引导教程。基础、实验室和数据模式会逐步显示工具。'},
    fr:{quickStartTitle:'PRISE EN MAIN',quickStart:'Choisissez un élément dans le tableau périodique ou lancez le tutoriel guidé. Les modes Base, Laboratoire et Données dévoilent progressivement les outils.'},
    it:{quickStartTitle:'AVVIO RAPIDO',quickStart:'Scegli un elemento nella tavola periodica o avvia il tutorial guidato. Le modalità Base, Laboratorio e Dati mostrano gli strumenti progressivamente.'},
    de:{quickStartTitle:'SCHNELLSTART',quickStart:'Wähle ein Element im Periodensystem oder starte das geführte Tutorial. Basis-, Labor- und Datenmodus zeigen Werkzeuge schrittweise.'},
    pt:{quickStartTitle:'INÍCIO RÁPIDO',quickStart:'Escolha um elemento na tabela periódica ou inicie o tutorial guiado. Os modos Básico, Laboratório e Dados revelam ferramentas progressivamente.'},
    ko:{quickStartTitle:'빠른 시작',quickStart:'주기율표에서 원소를 선택하거나 안내 튜토리얼을 시작하세요. 기본, 실험실, 데이터 모드에서 도구가 단계적으로 표시됩니다.'},
    ar:{quickStartTitle:'بدء سريع',quickStart:'اختر عنصراً من الجدول الدوري أو ابدأ الدليل التفاعلي. تعرض أوضاع الأساسي والمختبر والبيانات الأدوات تدريجياً.'}
  };
  for(const [locale,copy] of Object.entries(onboardingCopy)) {
    Object.assign(i18n.messages[locale],copy);
  }

  root.NULLA_UI_LABEL_KEYS=Object.freeze(keys);
})(globalThis);
