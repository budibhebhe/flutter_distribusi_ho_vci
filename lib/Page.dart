import 'package:get/get.dart';


import 'package:vci_001_flutter/SplashScreen.dart';
import 'package:vci_001_flutter/HomePage.dart';
import 'package:vci_001_flutter/LoginPage.dart';
import 'package:vci_001_flutter/FavoriteMenuPage.dart';

import 'package:vci_001_flutter/dashboard/Chart.dart';


import 'package:vci_001_flutter/new_otorisasi/NewOtorisasiList.dart';
import 'package:vci_001_flutter/new_otorisasi/ListDataOtorisasi.dart';
import 'package:vci_001_flutter/new_otorisasi/DetailDataOtorisasi.dart';
import 'package:vci_001_flutter/new_otorisasi/DetailTransaksiOtorisasi.dart';
import 'package:vci_001_flutter/new_otorisasi/HistoryOtorisasi.dart';

import 'package:vci_001_flutter/faktur/OtorisasiFaktur.dart';
import 'package:vci_001_flutter/faktur/HistoryOtorisasi.dart';
import 'package:vci_001_flutter/faktur/DetailDataOtorisasiFaktur.dart';
import 'package:vci_001_flutter/faktur/DetailOtorisasiFakturPage.dart';
import 'package:vci_001_flutter/faktur/DetailOtorisasiOutletPage.dart';

import 'package:vci_001_flutter/trackingproposal/TrackingProposalRoot.dart';
import 'package:vci_001_flutter/trackingproposal/DetailTrackingProposal.dart';

import 'package:vci_001_flutter/gocorp/GoCorp.dart';
import 'package:vci_001_flutter/gocorp/FormRequestGoCorp.dart';
import 'package:vci_001_flutter/gocorp/DetailDataPermintaanGoCorp.dart';

//import 'package:vci_001_flutter/scan_text/ScanText.dart';
import 'package:vci_001_flutter/scan_text/ScanBarcode.dart';


import 'package:vci_001_flutter/monitoring_stock_audit/ListMonitoringStock.dart';
import 'package:vci_001_flutter/monitoring_stock_audit/DetailMonitoringStock.dart';
import 'package:vci_001_flutter/monitoring_stock_audit/StockReportPage.dart';


import 'package:vci_001_flutter/powbi/PowerBIPage.dart';
import 'package:vci_001_flutter/powbi/PowerbiList.dart';

import 'package:vci_001_flutter/fitur/AbsenPage.dart';
import 'package:vci_001_flutter/npr/ApprovalPage.dart';


import 'package:vci_001_flutter/schedule/ScheduleNotePage.dart';

//menu
//import 'package:vci_001_flutter/fitur/Camera.dart';
//import 'package:vci_001_flutter/fitur/Maps.dart';
//import 'package:vci_001_flutter/fitur/Chart.dart';
List<GetPage> get RoutePages => _RoutePages;

List<GetPage> _RoutePages = [
GetPage(name: '/SplashScreen', page:()=> SplashScreen(),),
GetPage(name: '/HomePage', page:()=> HomePage(),),
GetPage(name: '/LoginPage', page:()=> LoginPage(),),

GetPage(name: '/DashboardChart', page:()=> DashboardChart(),),

GetPage(name: '/NewOtorisasiList', page:()=> ListNamaOtorsisasi(),),
GetPage(name: '/ListDataOtorisasi', page:()=> ListDataOtorisasi(),),
GetPage(name: '/DetailDataOtorisasi', page:()=> DetailDataOtorisasi(),),
GetPage(name: '/DetailTransaksiOtorisasi', page:()=> DetailTransaksiOtorisasi(),),
GetPage(name: '/HistoryOtorisasiNew', page:()=> HistoryOtorisasiNew(),),

GetPage(name: '/OtorisasiFaktur', page:()=> OtorisasiFaktur(),),
GetPage(name: '/HistoryOtorisasi', page:()=> HistoryOtorisasi(),),
GetPage(name: '/DetailDataOtorisasiFaktur', page:()=> DetailDataOtorisasiFaktur(),),
GetPage(name: '/DetailOtorisasiFakturPage', page:()=> DetailOtorisasiFakturPage(),),
GetPage(name: '/DetailOtorisasiOutletPage', page:()=> DetailOtorisasiOutletPage(),),

//proposal MKT
GetPage(name: '/TrackingProposalRoot', page:()=> TrackingProposalRoot(),),
GetPage(name: '/DetailTrackingProposal', page:()=> DetailTrackingProposal(),),


GetPage(name: '/GoCorp', page:()=> GoCorp(),),
GetPage(name: '/FormRequestGoCorp', page:()=> FormRequestGoCorp(),),
GetPage(name: '/DetailDataPermintaanGoCorp', page:()=> DetailDataPermintaanGoCorp(),),




GetPage(name: '/ListMonitoringStock', page:()=> ListMonitoringStock(),),
GetPage(name: '/DetailMonitoringStock', page:()=> DetailMonitoringStock(),),
GetPage(name: '/StockReportPage', page:()=> StockReportPage(),),


GetPage(name: '/PowerBIPage', page:()=> PowerBIPage(),),
 GetPage(name: '/PowerbiList', page:()=>PowerbiList(),),

GetPage(name: '/FavoriteMenuPage', page:()=> FavoriteMenuPage(),),

//GetPage(name: '/ScanText', page:()=> Scantext(),),
GetPage(name: '/ScanBarcode', page:()=> ScanBarcode(),),

GetPage(name: '/ScanEvent', page:()=> AbsenPage(),),

GetPage(name: '/Approvalnpr', page:()=> ApprovalPage(),),

GetPage(name: '/ScheduleNote', page:()=> ScheduleNotePage(),)

  //fitur
 //
 //GetPage(name: '/fitur', page:()=> MyAppFitur(),),    

];

