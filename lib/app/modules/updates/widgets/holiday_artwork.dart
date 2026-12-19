class HolidayArtwork {
  const HolidayArtwork._(
    this.thumbnailUrl,
    this.sourceFile,
    this.credit,
    this.license, {
    this.keepFullImage = false,
  });

  final String thumbnailUrl;
  final String sourceFile;
  final String credit;
  final String license;
  final bool keepFullImage;

  Uri get source =>
      Uri.https('commons.wikimedia.org', '/wiki/File:$sourceFile');

  static HolidayArtwork? forName(String? name) {
    final key = (name ?? '')
        .toLowerCase()
        .replaceAll(_apostrophes, '')
        .replaceAll(_separators, ' ')
        .trim()
        .replaceFirst(_suffix, '');
    return _byName[key];
  }

  static final _apostrophes = RegExp("['’]");
  static final _separators = RegExp('[^a-z0-9]+');
  static final _suffix = RegExp(r'(?: (?:holiday|festival|20\d{2}))+$');

  static const _diwali = HolidayArtwork._(
    "https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a9/Diya_Lamp.jpg/330px-Diya_Lamp.jpg",
    "Diya_Lamp.jpg",
    "Ara Basu",
    "CC BY-SA 4.0",
  );

  static const _holi = HolidayArtwork._(
    "https://upload.wikimedia.org/wikipedia/commons/thumb/f/f7/Holi_colors.jpg/330px-Holi_colors.jpg",
    "Holi_colors.jpg",
    "Prakash78",
    "CC BY-SA 4.0",
  );

  static const _ganesh = HolidayArtwork._(
    "https://upload.wikimedia.org/wikipedia/commons/thumb/6/65/Ganesh_Festival.jpg/330px-Ganesh_Festival.jpg",
    "Ganesh_Festival.jpg",
    "GourangaUK",
    "Public domain",
  );

  static const _onam = HolidayArtwork._(
    "https://thumb.wikimedia.org/wikipedia/commons/thumb/4/48/Onam_Pookalam.jpg/330px-Onam_Pookalam.jpg",
    "Onam_Pookalam.jpg",
    "Yugaljoshi",
    "CC BY-SA 4.0",
  );

  static const _pongal = HolidayArtwork._(
    "https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Pongal_pot_celebrations.jpg/330px-Pongal_pot_celebrations.jpg",
    "Pongal_pot_celebrations.jpg",
    "Bharmitha Selvaraj",
    "CC0 1.0",
  );

  static const _flag = HolidayArtwork._(
    "https://upload.wikimedia.org/wikipedia/commons/thumb/b/bc/Flag_of_India.png/330px-Flag_of_India.png",
    "Flag_of_India.png",
    "Flag of India",
    "Public domain",
    keepFullImage: true,
  );

  static const _rakhi = HolidayArtwork._(
    "https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f8/RakshaBandan.jpg/250px-RakshaBandan.jpg",
    "RakshaBandan.jpg",
    "Greeshma856",
    "CC0 1.0",
  );

  static const _dussehra = HolidayArtwork._(
    "https://thumb.wikimedia.org/wikipedia/commons/thumb/2/20/Ravana%27s_and_his_brothers%27_effigies.jpg/330px-Ravana%27s_and_his_brothers%27_effigies.jpg",
    "Ravana's_and_his_brothers'_effigies.jpg",
    "Tanuj_handa",
    "CC0 1.0",
  );

  static const _eid = HolidayArtwork._(
    "https://thumb.wikimedia.org/wikipedia/commons/thumb/7/78/Jama_masjid_on_the_occasion_of_Eid.jpg/330px-Jama_masjid_on_the_occasion_of_Eid.jpg",
    "Jama_masjid_on_the_occasion_of_Eid.jpg",
    "Rahul Singh gond",
    "CC BY-SA 4.0",
  );

  static const _christmas = HolidayArtwork._(
    "https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/ChristmasTree.JPG/250px-ChristmasTree.JPG",
    "ChristmasTree.JPG",
    "Kcdtsg",
    "Public domain",
  );

  static const _byName = <String, HolidayArtwork>{
    "diwali": _diwali,
    "deepavali": _diwali,
    "dipavali": _diwali,
    "deepawali": _diwali,
    "laxmi pujan": _diwali,
    "lakshmi puja": _diwali,
    "diwali laxmi pujan": _diwali,
    "diwali lakshmi puja": _diwali,
    "holi": _holi,
    "dhulandi": _holi,
    "dhulivandan": _holi,
    "rangwali holi": _holi,
    "dhulandi holi": _holi,
    "ganesh chaturthi": _ganesh,
    "ganesha chaturthi": _ganesh,
    "ganesh chathurthi": _ganesh,
    "ganesh utsav": _ganesh,
    "ganeshotsav": _ganesh,
    "vinayaka chaturthi": _ganesh,
    "ganpati": _ganesh,
    "ganpati chaturthi": _ganesh,
    "onam": _onam,
    "thiruvonam": _onam,
    "thiru onam": _onam,
    "pongal": _pongal,
    "thai pongal": _pongal,
    "mattu pongal": _pongal,
    "makar sankranti pongal": _pongal,
    "pongal makar sankranti": _pongal,
    "independence day": _flag,
    "indian independence day": _flag,
    "india independence day": _flag,
    "republic day": _flag,
    "indian republic day": _flag,
    "india republic day": _flag,
    "raksha bandhan": _rakhi,
    "rakshabandhan": _rakhi,
    "raksha bandan": _rakhi,
    "rakhi": _rakhi,
    "dussehra": _dussehra,
    "dushera": _dussehra,
    "dasara": _dussehra,
    "dashain": _dussehra,
    "vijayadashami": _dussehra,
    "vijaya dashami": _dussehra,
    "vijay dashami": _dussehra,
    "dussehra vijayadashami": _dussehra,
    "eid": _eid,
    "eid al fitr": _eid,
    "eid ul fitr": _eid,
    "eidulfitr": _eid,
    "id ul fitr": _eid,
    "ramzan eid": _eid,
    "ramadan eid": _eid,
    "christmas": _christmas,
    "christmas day": _christmas,
    "xmas": _christmas,
    "x mas": _christmas,
  };
}
