class MarketConstants {
  static const stocks = <String>[
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
    'ICICIBANK',
    'SBIN',
    'ITC',
    'LT',
    'BHARTIARTL',
    'AXISBANK',
  ];

  static const companyNames = <String, String>{
    'RELIANCE': 'Reliance Industries Ltd.',
    'TCS': 'Tata Consultancy Services',
    'INFY': 'Infosys Limited',
    'HDFCBANK': 'HDFC Bank Ltd.',
    'ICICIBANK': 'ICICI Bank Ltd.',
    'SBIN': 'State Bank of India',
    'ITC': 'ITC Limited',
    'LT': 'Larsen & Toubro Ltd.',
    'BHARTIARTL': 'Bharti Airtel Ltd.',
    'AXISBANK': 'Axis Bank Ltd.',
  };

  static const startingPricesPaise = <String, int>{
    'RELIANCE': 294850,
    'TCS': 327500,
    'INFY': 165250,
    'HDFCBANK': 198750,
    'ICICIBANK': 139650,
    'SBIN': 91250,
    'ITC': 41650,
    'LT': 385600,
    'BHARTIARTL': 214850,
    'AXISBANK': 124750,
  };

  static const tickInterval = Duration(milliseconds: 200);
  static const stressTickInterval = Duration(milliseconds: 20);
  static const defaultWalletPaise = 100000000; // ₹10,00,000
}
