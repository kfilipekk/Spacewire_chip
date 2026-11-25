module prog_mem_Brtl
  (input  clk,
   input  we,
   input  [7:0] waddr,
   input  [15:0] wdata,
   input  [23:0] raddr,
   output [63:0] rdata);
  wire [4095:0] mem;
  wire [1:0] n1126;
  wire [1:0] n1129;
  wire [5:0] n1131;
  wire [5:0] n1134;
  wire [5:0] n1139;
  wire [5:0] n1142;
  wire [5:0] n1145;
  wire [5:0] n1148;
  wire [5:0] n1151;
  wire [5:0] n1154;
  wire [5:0] n1157;
  wire [5:0] n1160;
  wire [63:0] n1163;
  reg [63:0] n1167;
  reg [4095:0] n1169;
  wire [1023:0] n1170;
  wire [15:0] n1171;
  wire [2047:0] n1172;
  wire [1023:0] n1173;
  wire [15:0] n1174;
  wire [3071:0] n1175;
  wire [1023:0] n1176;
  wire [15:0] n1177;
  wire [1023:0] n1178;
  wire [15:0] n1179;
  wire [7:0] n1180;
  wire n1181;
  wire n1182;
  wire n1183;
  wire n1184;
  wire n1185;
  wire n1186;
  wire n1187;
  wire n1188;
  wire n1189;
  wire n1190;
  wire n1191;
  wire n1192;
  wire n1193;
  wire n1194;
  wire n1195;
  wire n1196;
  wire n1197;
  wire n1198;
  wire n1199;
  wire n1200;
  wire n1201;
  wire n1202;
  wire n1203;
  wire n1204;
  wire n1205;
  wire n1206;
  wire n1207;
  wire n1208;
  wire n1209;
  wire n1210;
  wire n1211;
  wire n1212;
  wire n1213;
  wire n1214;
  wire n1215;
  wire n1216;
  wire n1217;
  wire n1218;
  wire n1219;
  wire n1220;
  wire n1221;
  wire n1222;
  wire n1223;
  wire n1224;
  wire n1225;
  wire n1226;
  wire n1227;
  wire n1228;
  wire n1229;
  wire n1230;
  wire n1231;
  wire n1232;
  wire n1233;
  wire n1234;
  wire n1235;
  wire n1236;
  wire n1237;
  wire n1238;
  wire n1239;
  wire n1240;
  wire n1241;
  wire n1242;
  wire n1243;
  wire n1244;
  wire n1245;
  wire n1246;
  wire n1247;
  wire n1248;
  wire n1249;
  wire n1250;
  wire n1251;
  wire n1252;
  wire n1253;
  wire n1254;
  wire n1255;
  wire n1256;
  wire n1257;
  wire n1258;
  wire n1259;
  wire n1260;
  wire n1261;
  wire n1262;
  wire n1263;
  wire n1264;
  wire n1265;
  wire n1266;
  wire n1267;
  wire n1268;
  wire n1269;
  wire n1270;
  wire n1271;
  wire n1272;
  wire n1273;
  wire n1274;
  wire n1275;
  wire n1276;
  wire n1277;
  wire n1278;
  wire n1279;
  wire n1280;
  wire n1281;
  wire n1282;
  wire n1283;
  wire n1284;
  wire n1285;
  wire n1286;
  wire n1287;
  wire n1288;
  wire n1289;
  wire n1290;
  wire n1291;
  wire n1292;
  wire n1293;
  wire n1294;
  wire n1295;
  wire n1296;
  wire n1297;
  wire n1298;
  wire n1299;
  wire n1300;
  wire n1301;
  wire n1302;
  wire n1303;
  wire n1304;
  wire n1305;
  wire n1306;
  wire n1307;
  wire n1308;
  wire n1309;
  wire n1310;
  wire n1311;
  wire n1312;
  wire n1313;
  wire n1314;
  wire n1315;
  wire n1316;
  wire n1317;
  wire n1318;
  wire n1319;
  wire n1320;
  wire n1321;
  wire n1322;
  wire n1323;
  wire n1324;
  wire n1325;
  wire n1326;
  wire n1327;
  wire n1328;
  wire n1329;
  wire n1330;
  wire n1331;
  wire n1332;
  wire n1333;
  wire n1334;
  wire n1335;
  wire n1336;
  wire n1337;
  wire n1338;
  wire n1339;
  wire n1340;
  wire n1341;
  wire n1342;
  wire n1343;
  wire n1344;
  wire n1345;
  wire n1346;
  wire n1347;
  wire n1348;
  wire n1349;
  wire n1350;
  wire n1351;
  wire n1352;
  wire n1353;
  wire n1354;
  wire n1355;
  wire n1356;
  wire n1357;
  wire n1358;
  wire n1359;
  wire n1360;
  wire n1361;
  wire n1362;
  wire n1363;
  wire n1364;
  wire n1365;
  wire n1366;
  wire n1367;
  wire n1368;
  wire n1369;
  wire n1370;
  wire n1371;
  wire n1372;
  wire n1373;
  wire n1374;
  wire n1375;
  wire n1376;
  wire n1377;
  wire n1378;
  wire n1379;
  wire n1380;
  wire n1381;
  wire n1382;
  wire n1383;
  wire n1384;
  wire n1385;
  wire n1386;
  wire n1387;
  wire n1388;
  wire n1389;
  wire n1390;
  wire n1391;
  wire n1392;
  wire n1393;
  wire n1394;
  wire n1395;
  wire n1396;
  wire n1397;
  wire n1398;
  wire n1399;
  wire n1400;
  wire n1401;
  wire n1402;
  wire n1403;
  wire n1404;
  wire n1405;
  wire n1406;
  wire n1407;
  wire n1408;
  wire n1409;
  wire n1410;
  wire n1411;
  wire n1412;
  wire n1413;
  wire n1414;
  wire n1415;
  wire n1416;
  wire n1417;
  wire n1418;
  wire n1419;
  wire n1420;
  wire n1421;
  wire n1422;
  wire n1423;
  wire n1424;
  wire n1425;
  wire n1426;
  wire n1427;
  wire n1428;
  wire n1429;
  wire n1430;
  wire n1431;
  wire n1432;
  wire n1433;
  wire n1434;
  wire n1435;
  wire n1436;
  wire n1437;
  wire n1438;
  wire n1439;
  wire n1440;
  wire n1441;
  wire n1442;
  wire n1443;
  wire n1444;
  wire n1445;
  wire n1446;
  wire n1447;
  wire n1448;
  wire n1449;
  wire n1450;
  wire n1451;
  wire n1452;
  wire n1453;
  wire n1454;
  wire n1455;
  wire n1456;
  wire n1457;
  wire n1458;
  wire n1459;
  wire n1460;
  wire n1461;
  wire n1462;
  wire n1463;
  wire n1464;
  wire n1465;
  wire n1466;
  wire n1467;
  wire n1468;
  wire n1469;
  wire n1470;
  wire n1471;
  wire n1472;
  wire n1473;
  wire n1474;
  wire n1475;
  wire n1476;
  wire n1477;
  wire n1478;
  wire n1479;
  wire n1480;
  wire n1481;
  wire n1482;
  wire n1483;
  wire n1484;
  wire n1485;
  wire n1486;
  wire n1487;
  wire n1488;
  wire n1489;
  wire n1490;
  wire n1491;
  wire n1492;
  wire n1493;
  wire n1494;
  wire n1495;
  wire n1496;
  wire n1497;
  wire n1498;
  wire n1499;
  wire n1500;
  wire n1501;
  wire n1502;
  wire n1503;
  wire n1504;
  wire n1505;
  wire n1506;
  wire n1507;
  wire n1508;
  wire n1509;
  wire n1510;
  wire n1511;
  wire n1512;
  wire n1513;
  wire n1514;
  wire n1515;
  wire n1516;
  wire n1517;
  wire n1518;
  wire n1519;
  wire n1520;
  wire n1521;
  wire n1522;
  wire n1523;
  wire n1524;
  wire n1525;
  wire n1526;
  wire n1527;
  wire n1528;
  wire n1529;
  wire n1530;
  wire n1531;
  wire n1532;
  wire n1533;
  wire n1534;
  wire n1535;
  wire n1536;
  wire n1537;
  wire n1538;
  wire n1539;
  wire n1540;
  wire n1541;
  wire n1542;
  wire n1543;
  wire n1544;
  wire n1545;
  wire n1546;
  wire n1547;
  wire n1548;
  wire n1549;
  wire n1550;
  wire n1551;
  wire n1552;
  wire n1553;
  wire n1554;
  wire n1555;
  wire n1556;
  wire n1557;
  wire n1558;
  wire n1559;
  wire n1560;
  wire n1561;
  wire n1562;
  wire n1563;
  wire n1564;
  wire n1565;
  wire n1566;
  wire n1567;
  wire n1568;
  wire n1569;
  wire n1570;
  wire n1571;
  wire n1572;
  wire n1573;
  wire n1574;
  wire n1575;
  wire n1576;
  wire n1577;
  wire n1578;
  wire n1579;
  wire n1580;
  wire n1581;
  wire n1582;
  wire n1583;
  wire n1584;
  wire n1585;
  wire n1586;
  wire n1587;
  wire n1588;
  wire n1589;
  wire n1590;
  wire n1591;
  wire n1592;
  wire n1593;
  wire n1594;
  wire n1595;
  wire n1596;
  wire n1597;
  wire n1598;
  wire n1599;
  wire n1600;
  wire n1601;
  wire n1602;
  wire n1603;
  wire n1604;
  wire n1605;
  wire n1606;
  wire n1607;
  wire n1608;
  wire n1609;
  wire n1610;
  wire n1611;
  wire n1612;
  wire n1613;
  wire n1614;
  wire n1615;
  wire n1616;
  wire n1617;
  wire n1618;
  wire n1619;
  wire n1620;
  wire n1621;
  wire n1622;
  wire n1623;
  wire n1624;
  wire n1625;
  wire n1626;
  wire n1627;
  wire n1628;
  wire n1629;
  wire n1630;
  wire n1631;
  wire n1632;
  wire n1633;
  wire n1634;
  wire n1635;
  wire n1636;
  wire n1637;
  wire n1638;
  wire n1639;
  wire n1640;
  wire n1641;
  wire n1642;
  wire n1643;
  wire n1644;
  wire n1645;
  wire n1646;
  wire n1647;
  wire n1648;
  wire n1649;
  wire n1650;
  wire n1651;
  wire n1652;
  wire n1653;
  wire n1654;
  wire n1655;
  wire n1656;
  wire n1657;
  wire n1658;
  wire n1659;
  wire n1660;
  wire n1661;
  wire n1662;
  wire n1663;
  wire n1664;
  wire n1665;
  wire n1666;
  wire n1667;
  wire n1668;
  wire n1669;
  wire n1670;
  wire n1671;
  wire n1672;
  wire n1673;
  wire n1674;
  wire n1675;
  wire n1676;
  wire n1677;
  wire n1678;
  wire n1679;
  wire n1680;
  wire n1681;
  wire n1682;
  wire n1683;
  wire n1684;
  wire n1685;
  wire n1686;
  wire n1687;
  wire n1688;
  wire n1689;
  wire n1690;
  wire n1691;
  wire n1692;
  wire n1693;
  wire n1694;
  wire n1695;
  wire n1696;
  wire n1697;
  wire n1698;
  wire n1699;
  wire n1700;
  wire n1701;
  wire n1702;
  wire n1703;
  wire n1704;
  wire [15:0] n1705;
  wire n1706;
  wire [15:0] n1707;
  wire [15:0] n1708;
  wire n1709;
  wire [15:0] n1710;
  wire [15:0] n1711;
  wire n1712;
  wire [15:0] n1713;
  wire [15:0] n1714;
  wire n1715;
  wire [15:0] n1716;
  wire [15:0] n1717;
  wire n1718;
  wire [15:0] n1719;
  wire [15:0] n1720;
  wire n1721;
  wire [15:0] n1722;
  wire [15:0] n1723;
  wire n1724;
  wire [15:0] n1725;
  wire [15:0] n1726;
  wire n1727;
  wire [15:0] n1728;
  wire [15:0] n1729;
  wire n1730;
  wire [15:0] n1731;
  wire [15:0] n1732;
  wire n1733;
  wire [15:0] n1734;
  wire [15:0] n1735;
  wire n1736;
  wire [15:0] n1737;
  wire [15:0] n1738;
  wire n1739;
  wire [15:0] n1740;
  wire [15:0] n1741;
  wire n1742;
  wire [15:0] n1743;
  wire [15:0] n1744;
  wire n1745;
  wire [15:0] n1746;
  wire [15:0] n1747;
  wire n1748;
  wire [15:0] n1749;
  wire [15:0] n1750;
  wire n1751;
  wire [15:0] n1752;
  wire [15:0] n1753;
  wire n1754;
  wire [15:0] n1755;
  wire [15:0] n1756;
  wire n1757;
  wire [15:0] n1758;
  wire [15:0] n1759;
  wire n1760;
  wire [15:0] n1761;
  wire [15:0] n1762;
  wire n1763;
  wire [15:0] n1764;
  wire [15:0] n1765;
  wire n1766;
  wire [15:0] n1767;
  wire [15:0] n1768;
  wire n1769;
  wire [15:0] n1770;
  wire [15:0] n1771;
  wire n1772;
  wire [15:0] n1773;
  wire [15:0] n1774;
  wire n1775;
  wire [15:0] n1776;
  wire [15:0] n1777;
  wire n1778;
  wire [15:0] n1779;
  wire [15:0] n1780;
  wire n1781;
  wire [15:0] n1782;
  wire [15:0] n1783;
  wire n1784;
  wire [15:0] n1785;
  wire [15:0] n1786;
  wire n1787;
  wire [15:0] n1788;
  wire [15:0] n1789;
  wire n1790;
  wire [15:0] n1791;
  wire [15:0] n1792;
  wire n1793;
  wire [15:0] n1794;
  wire [15:0] n1795;
  wire n1796;
  wire [15:0] n1797;
  wire [15:0] n1798;
  wire n1799;
  wire [15:0] n1800;
  wire [15:0] n1801;
  wire n1802;
  wire [15:0] n1803;
  wire [15:0] n1804;
  wire n1805;
  wire [15:0] n1806;
  wire [15:0] n1807;
  wire n1808;
  wire [15:0] n1809;
  wire [15:0] n1810;
  wire n1811;
  wire [15:0] n1812;
  wire [15:0] n1813;
  wire n1814;
  wire [15:0] n1815;
  wire [15:0] n1816;
  wire n1817;
  wire [15:0] n1818;
  wire [15:0] n1819;
  wire n1820;
  wire [15:0] n1821;
  wire [15:0] n1822;
  wire n1823;
  wire [15:0] n1824;
  wire [15:0] n1825;
  wire n1826;
  wire [15:0] n1827;
  wire [15:0] n1828;
  wire n1829;
  wire [15:0] n1830;
  wire [15:0] n1831;
  wire n1832;
  wire [15:0] n1833;
  wire [15:0] n1834;
  wire n1835;
  wire [15:0] n1836;
  wire [15:0] n1837;
  wire n1838;
  wire [15:0] n1839;
  wire [15:0] n1840;
  wire n1841;
  wire [15:0] n1842;
  wire [15:0] n1843;
  wire n1844;
  wire [15:0] n1845;
  wire [15:0] n1846;
  wire n1847;
  wire [15:0] n1848;
  wire [15:0] n1849;
  wire n1850;
  wire [15:0] n1851;
  wire [15:0] n1852;
  wire n1853;
  wire [15:0] n1854;
  wire [15:0] n1855;
  wire n1856;
  wire [15:0] n1857;
  wire [15:0] n1858;
  wire n1859;
  wire [15:0] n1860;
  wire [15:0] n1861;
  wire n1862;
  wire [15:0] n1863;
  wire [15:0] n1864;
  wire n1865;
  wire [15:0] n1866;
  wire [15:0] n1867;
  wire n1868;
  wire [15:0] n1869;
  wire [15:0] n1870;
  wire n1871;
  wire [15:0] n1872;
  wire [15:0] n1873;
  wire n1874;
  wire [15:0] n1875;
  wire [15:0] n1876;
  wire n1877;
  wire [15:0] n1878;
  wire [15:0] n1879;
  wire n1880;
  wire [15:0] n1881;
  wire [15:0] n1882;
  wire n1883;
  wire [15:0] n1884;
  wire [15:0] n1885;
  wire n1886;
  wire [15:0] n1887;
  wire [15:0] n1888;
  wire n1889;
  wire [15:0] n1890;
  wire [15:0] n1891;
  wire n1892;
  wire [15:0] n1893;
  wire [15:0] n1894;
  wire n1895;
  wire [15:0] n1896;
  wire [15:0] n1897;
  wire n1898;
  wire [15:0] n1899;
  wire [15:0] n1900;
  wire n1901;
  wire [15:0] n1902;
  wire [15:0] n1903;
  wire n1904;
  wire [15:0] n1905;
  wire [15:0] n1906;
  wire n1907;
  wire [15:0] n1908;
  wire [15:0] n1909;
  wire n1910;
  wire [15:0] n1911;
  wire [15:0] n1912;
  wire n1913;
  wire [15:0] n1914;
  wire [15:0] n1915;
  wire n1916;
  wire [15:0] n1917;
  wire [15:0] n1918;
  wire n1919;
  wire [15:0] n1920;
  wire [15:0] n1921;
  wire n1922;
  wire [15:0] n1923;
  wire [15:0] n1924;
  wire n1925;
  wire [15:0] n1926;
  wire [15:0] n1927;
  wire n1928;
  wire [15:0] n1929;
  wire [15:0] n1930;
  wire n1931;
  wire [15:0] n1932;
  wire [15:0] n1933;
  wire n1934;
  wire [15:0] n1935;
  wire [15:0] n1936;
  wire n1937;
  wire [15:0] n1938;
  wire [15:0] n1939;
  wire n1940;
  wire [15:0] n1941;
  wire [15:0] n1942;
  wire n1943;
  wire [15:0] n1944;
  wire [15:0] n1945;
  wire n1946;
  wire [15:0] n1947;
  wire [15:0] n1948;
  wire n1949;
  wire [15:0] n1950;
  wire [15:0] n1951;
  wire n1952;
  wire [15:0] n1953;
  wire [15:0] n1954;
  wire n1955;
  wire [15:0] n1956;
  wire [15:0] n1957;
  wire n1958;
  wire [15:0] n1959;
  wire [15:0] n1960;
  wire n1961;
  wire [15:0] n1962;
  wire [15:0] n1963;
  wire n1964;
  wire [15:0] n1965;
  wire [15:0] n1966;
  wire n1967;
  wire [15:0] n1968;
  wire [15:0] n1969;
  wire n1970;
  wire [15:0] n1971;
  wire [15:0] n1972;
  wire n1973;
  wire [15:0] n1974;
  wire [15:0] n1975;
  wire n1976;
  wire [15:0] n1977;
  wire [15:0] n1978;
  wire n1979;
  wire [15:0] n1980;
  wire [15:0] n1981;
  wire n1982;
  wire [15:0] n1983;
  wire [15:0] n1984;
  wire n1985;
  wire [15:0] n1986;
  wire [15:0] n1987;
  wire n1988;
  wire [15:0] n1989;
  wire [15:0] n1990;
  wire n1991;
  wire [15:0] n1992;
  wire [15:0] n1993;
  wire n1994;
  wire [15:0] n1995;
  wire [15:0] n1996;
  wire n1997;
  wire [15:0] n1998;
  wire [15:0] n1999;
  wire n2000;
  wire [15:0] n2001;
  wire [15:0] n2002;
  wire n2003;
  wire [15:0] n2004;
  wire [15:0] n2005;
  wire n2006;
  wire [15:0] n2007;
  wire [15:0] n2008;
  wire n2009;
  wire [15:0] n2010;
  wire [15:0] n2011;
  wire n2012;
  wire [15:0] n2013;
  wire [15:0] n2014;
  wire n2015;
  wire [15:0] n2016;
  wire [15:0] n2017;
  wire n2018;
  wire [15:0] n2019;
  wire [15:0] n2020;
  wire n2021;
  wire [15:0] n2022;
  wire [15:0] n2023;
  wire n2024;
  wire [15:0] n2025;
  wire [15:0] n2026;
  wire n2027;
  wire [15:0] n2028;
  wire [15:0] n2029;
  wire n2030;
  wire [15:0] n2031;
  wire [15:0] n2032;
  wire n2033;
  wire [15:0] n2034;
  wire [15:0] n2035;
  wire n2036;
  wire [15:0] n2037;
  wire [15:0] n2038;
  wire n2039;
  wire [15:0] n2040;
  wire [15:0] n2041;
  wire n2042;
  wire [15:0] n2043;
  wire [15:0] n2044;
  wire n2045;
  wire [15:0] n2046;
  wire [15:0] n2047;
  wire n2048;
  wire [15:0] n2049;
  wire [15:0] n2050;
  wire n2051;
  wire [15:0] n2052;
  wire [15:0] n2053;
  wire n2054;
  wire [15:0] n2055;
  wire [15:0] n2056;
  wire n2057;
  wire [15:0] n2058;
  wire [15:0] n2059;
  wire n2060;
  wire [15:0] n2061;
  wire [15:0] n2062;
  wire n2063;
  wire [15:0] n2064;
  wire [15:0] n2065;
  wire n2066;
  wire [15:0] n2067;
  wire [15:0] n2068;
  wire n2069;
  wire [15:0] n2070;
  wire [15:0] n2071;
  wire n2072;
  wire [15:0] n2073;
  wire [15:0] n2074;
  wire n2075;
  wire [15:0] n2076;
  wire [15:0] n2077;
  wire n2078;
  wire [15:0] n2079;
  wire [15:0] n2080;
  wire n2081;
  wire [15:0] n2082;
  wire [15:0] n2083;
  wire n2084;
  wire [15:0] n2085;
  wire [15:0] n2086;
  wire n2087;
  wire [15:0] n2088;
  wire [15:0] n2089;
  wire n2090;
  wire [15:0] n2091;
  wire [15:0] n2092;
  wire n2093;
  wire [15:0] n2094;
  wire [15:0] n2095;
  wire n2096;
  wire [15:0] n2097;
  wire [15:0] n2098;
  wire n2099;
  wire [15:0] n2100;
  wire [15:0] n2101;
  wire n2102;
  wire [15:0] n2103;
  wire [15:0] n2104;
  wire n2105;
  wire [15:0] n2106;
  wire [15:0] n2107;
  wire n2108;
  wire [15:0] n2109;
  wire [15:0] n2110;
  wire n2111;
  wire [15:0] n2112;
  wire [15:0] n2113;
  wire n2114;
  wire [15:0] n2115;
  wire [15:0] n2116;
  wire n2117;
  wire [15:0] n2118;
  wire [15:0] n2119;
  wire n2120;
  wire [15:0] n2121;
  wire [15:0] n2122;
  wire n2123;
  wire [15:0] n2124;
  wire [15:0] n2125;
  wire n2126;
  wire [15:0] n2127;
  wire [15:0] n2128;
  wire n2129;
  wire [15:0] n2130;
  wire [15:0] n2131;
  wire n2132;
  wire [15:0] n2133;
  wire [15:0] n2134;
  wire n2135;
  wire [15:0] n2136;
  wire [15:0] n2137;
  wire n2138;
  wire [15:0] n2139;
  wire [15:0] n2140;
  wire n2141;
  wire [15:0] n2142;
  wire [15:0] n2143;
  wire n2144;
  wire [15:0] n2145;
  wire [15:0] n2146;
  wire n2147;
  wire [15:0] n2148;
  wire [15:0] n2149;
  wire n2150;
  wire [15:0] n2151;
  wire [15:0] n2152;
  wire n2153;
  wire [15:0] n2154;
  wire [15:0] n2155;
  wire n2156;
  wire [15:0] n2157;
  wire [15:0] n2158;
  wire n2159;
  wire [15:0] n2160;
  wire [15:0] n2161;
  wire n2162;
  wire [15:0] n2163;
  wire [15:0] n2164;
  wire n2165;
  wire [15:0] n2166;
  wire [15:0] n2167;
  wire n2168;
  wire [15:0] n2169;
  wire [15:0] n2170;
  wire n2171;
  wire [15:0] n2172;
  wire [15:0] n2173;
  wire n2174;
  wire [15:0] n2175;
  wire [15:0] n2176;
  wire n2177;
  wire [15:0] n2178;
  wire [15:0] n2179;
  wire n2180;
  wire [15:0] n2181;
  wire [15:0] n2182;
  wire n2183;
  wire [15:0] n2184;
  wire [15:0] n2185;
  wire n2186;
  wire [15:0] n2187;
  wire [15:0] n2188;
  wire n2189;
  wire [15:0] n2190;
  wire [15:0] n2191;
  wire n2192;
  wire [15:0] n2193;
  wire [15:0] n2194;
  wire n2195;
  wire [15:0] n2196;
  wire [15:0] n2197;
  wire n2198;
  wire [15:0] n2199;
  wire [15:0] n2200;
  wire n2201;
  wire [15:0] n2202;
  wire [15:0] n2203;
  wire n2204;
  wire [15:0] n2205;
  wire [15:0] n2206;
  wire n2207;
  wire [15:0] n2208;
  wire [15:0] n2209;
  wire n2210;
  wire [15:0] n2211;
  wire [15:0] n2212;
  wire n2213;
  wire [15:0] n2214;
  wire [15:0] n2215;
  wire n2216;
  wire [15:0] n2217;
  wire [15:0] n2218;
  wire n2219;
  wire [15:0] n2220;
  wire [15:0] n2221;
  wire n2222;
  wire [15:0] n2223;
  wire [15:0] n2224;
  wire n2225;
  wire [15:0] n2226;
  wire [15:0] n2227;
  wire n2228;
  wire [15:0] n2229;
  wire [15:0] n2230;
  wire n2231;
  wire [15:0] n2232;
  wire [15:0] n2233;
  wire n2234;
  wire [15:0] n2235;
  wire [15:0] n2236;
  wire n2237;
  wire [15:0] n2238;
  wire [15:0] n2239;
  wire n2240;
  wire [15:0] n2241;
  wire [15:0] n2242;
  wire n2243;
  wire [15:0] n2244;
  wire [15:0] n2245;
  wire n2246;
  wire [15:0] n2247;
  wire [15:0] n2248;
  wire n2249;
  wire [15:0] n2250;
  wire [15:0] n2251;
  wire n2252;
  wire [15:0] n2253;
  wire [15:0] n2254;
  wire n2255;
  wire [15:0] n2256;
  wire [15:0] n2257;
  wire n2258;
  wire [15:0] n2259;
  wire [15:0] n2260;
  wire n2261;
  wire [15:0] n2262;
  wire [15:0] n2263;
  wire n2264;
  wire [15:0] n2265;
  wire [15:0] n2266;
  wire n2267;
  wire [15:0] n2268;
  wire [15:0] n2269;
  wire n2270;
  wire [15:0] n2271;
  wire [15:0] n2272;
  wire n2273;
  wire [15:0] n2274;
  wire [15:0] n2275;
  wire n2276;
  wire [15:0] n2277;
  wire [15:0] n2278;
  wire n2279;
  wire [15:0] n2280;
  wire [15:0] n2281;
  wire n2282;
  wire [15:0] n2283;
  wire [15:0] n2284;
  wire n2285;
  wire [15:0] n2286;
  wire [15:0] n2287;
  wire n2288;
  wire [15:0] n2289;
  wire [15:0] n2290;
  wire n2291;
  wire [15:0] n2292;
  wire [15:0] n2293;
  wire n2294;
  wire [15:0] n2295;
  wire [15:0] n2296;
  wire n2297;
  wire [15:0] n2298;
  wire [15:0] n2299;
  wire n2300;
  wire [15:0] n2301;
  wire [15:0] n2302;
  wire n2303;
  wire [15:0] n2304;
  wire [15:0] n2305;
  wire n2306;
  wire [15:0] n2307;
  wire [15:0] n2308;
  wire n2309;
  wire [15:0] n2310;
  wire [15:0] n2311;
  wire n2312;
  wire [15:0] n2313;
  wire [15:0] n2314;
  wire n2315;
  wire [15:0] n2316;
  wire [15:0] n2317;
  wire n2318;
  wire [15:0] n2319;
  wire [15:0] n2320;
  wire n2321;
  wire [15:0] n2322;
  wire [15:0] n2323;
  wire n2324;
  wire [15:0] n2325;
  wire [15:0] n2326;
  wire n2327;
  wire [15:0] n2328;
  wire [15:0] n2329;
  wire n2330;
  wire [15:0] n2331;
  wire [15:0] n2332;
  wire n2333;
  wire [15:0] n2334;
  wire [15:0] n2335;
  wire n2336;
  wire [15:0] n2337;
  wire [15:0] n2338;
  wire n2339;
  wire [15:0] n2340;
  wire [15:0] n2341;
  wire n2342;
  wire [15:0] n2343;
  wire [15:0] n2344;
  wire n2345;
  wire [15:0] n2346;
  wire [15:0] n2347;
  wire n2348;
  wire [15:0] n2349;
  wire [15:0] n2350;
  wire n2351;
  wire [15:0] n2352;
  wire [15:0] n2353;
  wire n2354;
  wire [15:0] n2355;
  wire [15:0] n2356;
  wire n2357;
  wire [15:0] n2358;
  wire [15:0] n2359;
  wire n2360;
  wire [15:0] n2361;
  wire [15:0] n2362;
  wire n2363;
  wire [15:0] n2364;
  wire [15:0] n2365;
  wire n2366;
  wire [15:0] n2367;
  wire [15:0] n2368;
  wire n2369;
  wire [15:0] n2370;
  wire [15:0] n2371;
  wire n2372;
  wire [15:0] n2373;
  wire [15:0] n2374;
  wire n2375;
  wire [15:0] n2376;
  wire [15:0] n2377;
  wire n2378;
  wire [15:0] n2379;
  wire [15:0] n2380;
  wire n2381;
  wire [15:0] n2382;
  wire [15:0] n2383;
  wire n2384;
  wire [15:0] n2385;
  wire [15:0] n2386;
  wire n2387;
  wire [15:0] n2388;
  wire [15:0] n2389;
  wire n2390;
  wire [15:0] n2391;
  wire [15:0] n2392;
  wire n2393;
  wire [15:0] n2394;
  wire [15:0] n2395;
  wire n2396;
  wire [15:0] n2397;
  wire [15:0] n2398;
  wire n2399;
  wire [15:0] n2400;
  wire [15:0] n2401;
  wire n2402;
  wire [15:0] n2403;
  wire [15:0] n2404;
  wire n2405;
  wire [15:0] n2406;
  wire [15:0] n2407;
  wire n2408;
  wire [15:0] n2409;
  wire [15:0] n2410;
  wire n2411;
  wire [15:0] n2412;
  wire [15:0] n2413;
  wire n2414;
  wire [15:0] n2415;
  wire [15:0] n2416;
  wire n2417;
  wire [15:0] n2418;
  wire [15:0] n2419;
  wire n2420;
  wire [15:0] n2421;
  wire [15:0] n2422;
  wire n2423;
  wire [15:0] n2424;
  wire [15:0] n2425;
  wire n2426;
  wire [15:0] n2427;
  wire [15:0] n2428;
  wire n2429;
  wire [15:0] n2430;
  wire [15:0] n2431;
  wire n2432;
  wire [15:0] n2433;
  wire [15:0] n2434;
  wire n2435;
  wire [15:0] n2436;
  wire [15:0] n2437;
  wire n2438;
  wire [15:0] n2439;
  wire [15:0] n2440;
  wire n2441;
  wire [15:0] n2442;
  wire [15:0] n2443;
  wire n2444;
  wire [15:0] n2445;
  wire [15:0] n2446;
  wire n2447;
  wire [15:0] n2448;
  wire [15:0] n2449;
  wire n2450;
  wire [15:0] n2451;
  wire [15:0] n2452;
  wire n2453;
  wire [15:0] n2454;
  wire [15:0] n2455;
  wire n2456;
  wire [15:0] n2457;
  wire [15:0] n2458;
  wire n2459;
  wire [15:0] n2460;
  wire [15:0] n2461;
  wire n2462;
  wire [15:0] n2463;
  wire [15:0] n2464;
  wire n2465;
  wire [15:0] n2466;
  wire [15:0] n2467;
  wire n2468;
  wire [15:0] n2469;
  wire [15:0] n2470;
  wire n2471;
  wire [15:0] n2472;
  wire [4095:0] n2473;
  assign rdata = n1167; //(module output)
  /*# prog_mem.vhdl:23:12 */
  assign mem = n1169; // (signal)
  /*# prog_mem.vhdl:29:37 */
  assign n1126 = waddr[7:6]; // extract
  /*# prog_mem.vhdl:29:21 */
  assign n1129 = 2'b11 - n1126;
  /*# prog_mem.vhdl:29:68 */
  assign n1131 = waddr[5:0]; // extract
  /*# prog_mem.vhdl:29:52 */
  assign n1134 = 6'b111111 - n1131;
  /*# prog_mem.vhdl:32:52 */
  assign n1139 = raddr[23:18]; // extract
  /*# prog_mem.vhdl:32:36 */
  assign n1142 = 6'b111111 - n1139;
  /*# prog_mem.vhdl:32:52 */
  assign n1145 = raddr[17:12]; // extract
  /*# prog_mem.vhdl:32:36 */
  assign n1148 = 6'b111111 - n1145;
  /*# prog_mem.vhdl:32:52 */
  assign n1151 = raddr[11:6]; // extract
  /*# prog_mem.vhdl:32:36 */
  assign n1154 = 6'b111111 - n1151;
  /*# prog_mem.vhdl:32:52 */
  assign n1157 = raddr[5:0]; // extract
  /*# prog_mem.vhdl:32:36 */
  assign n1160 = 6'b111111 - n1157;
  /*# prog_mem.vhdl:27:9 */
  assign n1163 = {n1171, n1174, n1177, n1179};
  /*# prog_mem.vhdl:27:9 */
  always @(posedge clk)
    n1167 <= n1163;
  /*# prog_mem.vhdl:27:9 */
  always @(posedge clk)
    n1169 <= n2473;
  /*# prog_mem.vhdl:32:35 */
  assign n1170 = mem[4095:3072]; // extract
  /*# prog_mem.vhdl:32:36 */
  assign n1171 = n1170[n1142 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:32:35 */
  assign n1172 = mem[4095:2048]; // extract
  /*# prog_mem.vhdl:32:36 */
  assign n1173 = n1172[1023:0];  // trunc
  /*# prog_mem.vhdl:32:36 */
  assign n1174 = n1173[n1148 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:32:35 */
  assign n1175 = mem[4095:1024]; // extract
  /*# prog_mem.vhdl:32:36 */
  assign n1176 = n1175[1023:0];  // trunc
  /*# prog_mem.vhdl:32:36 */
  assign n1177 = n1176[n1154 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:32:36 */
  assign n1178 = mem[1023:0];  // trunc
  /*# prog_mem.vhdl:32:36 */
  assign n1179 = n1178[n1160 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:29:21 */
  assign n1180 = {n1129, n1134};
  /*# prog_mem.vhdl:29:17 */
  assign n1181 = n1180[7]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1182 = ~n1181;
  /*# prog_mem.vhdl:29:17 */
  assign n1183 = n1180[6]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1184 = ~n1183;
  /*# prog_mem.vhdl:29:17 */
  assign n1185 = n1182 & n1184;
  /*# prog_mem.vhdl:29:17 */
  assign n1186 = n1182 & n1183;
  /*# prog_mem.vhdl:29:17 */
  assign n1187 = n1181 & n1184;
  /*# prog_mem.vhdl:29:17 */
  assign n1188 = n1181 & n1183;
  /*# prog_mem.vhdl:29:17 */
  assign n1189 = n1180[5]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1190 = ~n1189;
  /*# prog_mem.vhdl:29:17 */
  assign n1191 = n1185 & n1190;
  /*# prog_mem.vhdl:29:17 */
  assign n1192 = n1185 & n1189;
  /*# prog_mem.vhdl:29:17 */
  assign n1193 = n1186 & n1190;
  /*# prog_mem.vhdl:29:17 */
  assign n1194 = n1186 & n1189;
  /*# prog_mem.vhdl:29:17 */
  assign n1195 = n1187 & n1190;
  /*# prog_mem.vhdl:29:17 */
  assign n1196 = n1187 & n1189;
  /*# prog_mem.vhdl:29:17 */
  assign n1197 = n1188 & n1190;
  /*# prog_mem.vhdl:29:17 */
  assign n1198 = n1188 & n1189;
  /*# prog_mem.vhdl:29:17 */
  assign n1199 = n1180[4]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1200 = ~n1199;
  /*# prog_mem.vhdl:29:17 */
  assign n1201 = n1191 & n1200;
  /*# prog_mem.vhdl:29:17 */
  assign n1202 = n1191 & n1199;
  /*# prog_mem.vhdl:29:17 */
  assign n1203 = n1192 & n1200;
  /*# prog_mem.vhdl:29:17 */
  assign n1204 = n1192 & n1199;
  /*# prog_mem.vhdl:29:17 */
  assign n1205 = n1193 & n1200;
  /*# prog_mem.vhdl:29:17 */
  assign n1206 = n1193 & n1199;
  /*# prog_mem.vhdl:29:17 */
  assign n1207 = n1194 & n1200;
  /*# prog_mem.vhdl:29:17 */
  assign n1208 = n1194 & n1199;
  /*# prog_mem.vhdl:29:17 */
  assign n1209 = n1195 & n1200;
  /*# prog_mem.vhdl:29:17 */
  assign n1210 = n1195 & n1199;
  /*# prog_mem.vhdl:29:17 */
  assign n1211 = n1196 & n1200;
  /*# prog_mem.vhdl:29:17 */
  assign n1212 = n1196 & n1199;
  /*# prog_mem.vhdl:29:17 */
  assign n1213 = n1197 & n1200;
  /*# prog_mem.vhdl:29:17 */
  assign n1214 = n1197 & n1199;
  /*# prog_mem.vhdl:29:17 */
  assign n1215 = n1198 & n1200;
  /*# prog_mem.vhdl:29:17 */
  assign n1216 = n1198 & n1199;
  /*# prog_mem.vhdl:29:17 */
  assign n1217 = n1180[3]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1218 = ~n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1219 = n1201 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1220 = n1201 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1221 = n1202 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1222 = n1202 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1223 = n1203 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1224 = n1203 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1225 = n1204 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1226 = n1204 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1227 = n1205 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1228 = n1205 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1229 = n1206 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1230 = n1206 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1231 = n1207 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1232 = n1207 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1233 = n1208 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1234 = n1208 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1235 = n1209 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1236 = n1209 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1237 = n1210 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1238 = n1210 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1239 = n1211 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1240 = n1211 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1241 = n1212 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1242 = n1212 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1243 = n1213 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1244 = n1213 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1245 = n1214 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1246 = n1214 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1247 = n1215 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1248 = n1215 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1249 = n1216 & n1218;
  /*# prog_mem.vhdl:29:17 */
  assign n1250 = n1216 & n1217;
  /*# prog_mem.vhdl:29:17 */
  assign n1251 = n1180[2]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1252 = ~n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1253 = n1219 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1254 = n1219 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1255 = n1220 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1256 = n1220 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1257 = n1221 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1258 = n1221 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1259 = n1222 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1260 = n1222 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1261 = n1223 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1262 = n1223 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1263 = n1224 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1264 = n1224 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1265 = n1225 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1266 = n1225 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1267 = n1226 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1268 = n1226 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1269 = n1227 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1270 = n1227 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1271 = n1228 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1272 = n1228 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1273 = n1229 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1274 = n1229 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1275 = n1230 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1276 = n1230 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1277 = n1231 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1278 = n1231 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1279 = n1232 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1280 = n1232 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1281 = n1233 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1282 = n1233 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1283 = n1234 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1284 = n1234 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1285 = n1235 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1286 = n1235 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1287 = n1236 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1288 = n1236 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1289 = n1237 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1290 = n1237 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1291 = n1238 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1292 = n1238 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1293 = n1239 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1294 = n1239 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1295 = n1240 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1296 = n1240 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1297 = n1241 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1298 = n1241 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1299 = n1242 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1300 = n1242 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1301 = n1243 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1302 = n1243 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1303 = n1244 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1304 = n1244 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1305 = n1245 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1306 = n1245 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1307 = n1246 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1308 = n1246 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1309 = n1247 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1310 = n1247 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1311 = n1248 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1312 = n1248 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1313 = n1249 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1314 = n1249 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1315 = n1250 & n1252;
  /*# prog_mem.vhdl:29:17 */
  assign n1316 = n1250 & n1251;
  /*# prog_mem.vhdl:29:17 */
  assign n1317 = n1180[1]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1318 = ~n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1319 = n1253 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1320 = n1253 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1321 = n1254 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1322 = n1254 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1323 = n1255 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1324 = n1255 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1325 = n1256 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1326 = n1256 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1327 = n1257 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1328 = n1257 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1329 = n1258 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1330 = n1258 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1331 = n1259 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1332 = n1259 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1333 = n1260 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1334 = n1260 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1335 = n1261 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1336 = n1261 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1337 = n1262 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1338 = n1262 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1339 = n1263 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1340 = n1263 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1341 = n1264 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1342 = n1264 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1343 = n1265 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1344 = n1265 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1345 = n1266 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1346 = n1266 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1347 = n1267 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1348 = n1267 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1349 = n1268 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1350 = n1268 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1351 = n1269 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1352 = n1269 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1353 = n1270 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1354 = n1270 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1355 = n1271 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1356 = n1271 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1357 = n1272 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1358 = n1272 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1359 = n1273 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1360 = n1273 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1361 = n1274 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1362 = n1274 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1363 = n1275 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1364 = n1275 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1365 = n1276 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1366 = n1276 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1367 = n1277 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1368 = n1277 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1369 = n1278 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1370 = n1278 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1371 = n1279 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1372 = n1279 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1373 = n1280 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1374 = n1280 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1375 = n1281 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1376 = n1281 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1377 = n1282 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1378 = n1282 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1379 = n1283 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1380 = n1283 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1381 = n1284 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1382 = n1284 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1383 = n1285 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1384 = n1285 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1385 = n1286 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1386 = n1286 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1387 = n1287 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1388 = n1287 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1389 = n1288 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1390 = n1288 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1391 = n1289 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1392 = n1289 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1393 = n1290 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1394 = n1290 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1395 = n1291 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1396 = n1291 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1397 = n1292 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1398 = n1292 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1399 = n1293 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1400 = n1293 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1401 = n1294 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1402 = n1294 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1403 = n1295 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1404 = n1295 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1405 = n1296 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1406 = n1296 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1407 = n1297 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1408 = n1297 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1409 = n1298 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1410 = n1298 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1411 = n1299 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1412 = n1299 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1413 = n1300 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1414 = n1300 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1415 = n1301 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1416 = n1301 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1417 = n1302 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1418 = n1302 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1419 = n1303 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1420 = n1303 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1421 = n1304 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1422 = n1304 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1423 = n1305 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1424 = n1305 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1425 = n1306 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1426 = n1306 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1427 = n1307 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1428 = n1307 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1429 = n1308 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1430 = n1308 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1431 = n1309 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1432 = n1309 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1433 = n1310 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1434 = n1310 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1435 = n1311 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1436 = n1311 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1437 = n1312 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1438 = n1312 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1439 = n1313 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1440 = n1313 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1441 = n1314 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1442 = n1314 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1443 = n1315 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1444 = n1315 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1445 = n1316 & n1318;
  /*# prog_mem.vhdl:29:17 */
  assign n1446 = n1316 & n1317;
  /*# prog_mem.vhdl:29:17 */
  assign n1447 = n1180[0]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1448 = ~n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1449 = n1319 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1450 = n1319 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1451 = n1320 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1452 = n1320 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1453 = n1321 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1454 = n1321 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1455 = n1322 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1456 = n1322 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1457 = n1323 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1458 = n1323 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1459 = n1324 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1460 = n1324 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1461 = n1325 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1462 = n1325 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1463 = n1326 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1464 = n1326 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1465 = n1327 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1466 = n1327 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1467 = n1328 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1468 = n1328 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1469 = n1329 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1470 = n1329 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1471 = n1330 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1472 = n1330 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1473 = n1331 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1474 = n1331 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1475 = n1332 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1476 = n1332 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1477 = n1333 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1478 = n1333 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1479 = n1334 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1480 = n1334 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1481 = n1335 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1482 = n1335 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1483 = n1336 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1484 = n1336 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1485 = n1337 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1486 = n1337 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1487 = n1338 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1488 = n1338 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1489 = n1339 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1490 = n1339 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1491 = n1340 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1492 = n1340 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1493 = n1341 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1494 = n1341 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1495 = n1342 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1496 = n1342 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1497 = n1343 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1498 = n1343 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1499 = n1344 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1500 = n1344 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1501 = n1345 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1502 = n1345 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1503 = n1346 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1504 = n1346 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1505 = n1347 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1506 = n1347 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1507 = n1348 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1508 = n1348 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1509 = n1349 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1510 = n1349 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1511 = n1350 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1512 = n1350 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1513 = n1351 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1514 = n1351 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1515 = n1352 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1516 = n1352 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1517 = n1353 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1518 = n1353 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1519 = n1354 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1520 = n1354 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1521 = n1355 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1522 = n1355 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1523 = n1356 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1524 = n1356 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1525 = n1357 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1526 = n1357 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1527 = n1358 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1528 = n1358 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1529 = n1359 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1530 = n1359 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1531 = n1360 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1532 = n1360 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1533 = n1361 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1534 = n1361 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1535 = n1362 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1536 = n1362 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1537 = n1363 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1538 = n1363 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1539 = n1364 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1540 = n1364 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1541 = n1365 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1542 = n1365 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1543 = n1366 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1544 = n1366 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1545 = n1367 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1546 = n1367 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1547 = n1368 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1548 = n1368 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1549 = n1369 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1550 = n1369 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1551 = n1370 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1552 = n1370 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1553 = n1371 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1554 = n1371 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1555 = n1372 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1556 = n1372 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1557 = n1373 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1558 = n1373 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1559 = n1374 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1560 = n1374 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1561 = n1375 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1562 = n1375 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1563 = n1376 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1564 = n1376 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1565 = n1377 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1566 = n1377 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1567 = n1378 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1568 = n1378 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1569 = n1379 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1570 = n1379 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1571 = n1380 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1572 = n1380 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1573 = n1381 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1574 = n1381 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1575 = n1382 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1576 = n1382 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1577 = n1383 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1578 = n1383 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1579 = n1384 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1580 = n1384 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1581 = n1385 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1582 = n1385 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1583 = n1386 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1584 = n1386 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1585 = n1387 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1586 = n1387 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1587 = n1388 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1588 = n1388 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1589 = n1389 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1590 = n1389 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1591 = n1390 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1592 = n1390 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1593 = n1391 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1594 = n1391 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1595 = n1392 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1596 = n1392 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1597 = n1393 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1598 = n1393 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1599 = n1394 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1600 = n1394 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1601 = n1395 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1602 = n1395 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1603 = n1396 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1604 = n1396 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1605 = n1397 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1606 = n1397 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1607 = n1398 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1608 = n1398 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1609 = n1399 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1610 = n1399 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1611 = n1400 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1612 = n1400 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1613 = n1401 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1614 = n1401 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1615 = n1402 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1616 = n1402 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1617 = n1403 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1618 = n1403 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1619 = n1404 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1620 = n1404 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1621 = n1405 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1622 = n1405 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1623 = n1406 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1624 = n1406 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1625 = n1407 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1626 = n1407 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1627 = n1408 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1628 = n1408 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1629 = n1409 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1630 = n1409 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1631 = n1410 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1632 = n1410 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1633 = n1411 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1634 = n1411 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1635 = n1412 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1636 = n1412 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1637 = n1413 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1638 = n1413 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1639 = n1414 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1640 = n1414 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1641 = n1415 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1642 = n1415 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1643 = n1416 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1644 = n1416 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1645 = n1417 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1646 = n1417 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1647 = n1418 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1648 = n1418 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1649 = n1419 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1650 = n1419 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1651 = n1420 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1652 = n1420 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1653 = n1421 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1654 = n1421 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1655 = n1422 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1656 = n1422 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1657 = n1423 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1658 = n1423 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1659 = n1424 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1660 = n1424 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1661 = n1425 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1662 = n1425 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1663 = n1426 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1664 = n1426 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1665 = n1427 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1666 = n1427 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1667 = n1428 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1668 = n1428 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1669 = n1429 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1670 = n1429 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1671 = n1430 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1672 = n1430 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1673 = n1431 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1674 = n1431 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1675 = n1432 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1676 = n1432 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1677 = n1433 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1678 = n1433 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1679 = n1434 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1680 = n1434 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1681 = n1435 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1682 = n1435 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1683 = n1436 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1684 = n1436 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1685 = n1437 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1686 = n1437 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1687 = n1438 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1688 = n1438 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1689 = n1439 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1690 = n1439 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1691 = n1440 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1692 = n1440 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1693 = n1441 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1694 = n1441 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1695 = n1442 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1696 = n1442 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1697 = n1443 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1698 = n1443 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1699 = n1444 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1700 = n1444 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1701 = n1445 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1702 = n1445 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1703 = n1446 & n1448;
  /*# prog_mem.vhdl:29:17 */
  assign n1704 = n1446 & n1447;
  /*# prog_mem.vhdl:29:17 */
  assign n1705 = mem[15:0]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1706 = n1449 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1707 = n1706 ? wdata : n1705;
  /*# prog_mem.vhdl:29:17 */
  assign n1708 = mem[31:16]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1709 = n1450 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1710 = n1709 ? wdata : n1708;
  /*# prog_mem.vhdl:29:17 */
  assign n1711 = mem[47:32]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1712 = n1451 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1713 = n1712 ? wdata : n1711;
  /*# prog_mem.vhdl:29:17 */
  assign n1714 = mem[63:48]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1715 = n1452 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1716 = n1715 ? wdata : n1714;
  /*# prog_mem.vhdl:29:17 */
  assign n1717 = mem[79:64]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1718 = n1453 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1719 = n1718 ? wdata : n1717;
  /*# prog_mem.vhdl:29:17 */
  assign n1720 = mem[95:80]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1721 = n1454 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1722 = n1721 ? wdata : n1720;
  /*# prog_mem.vhdl:29:17 */
  assign n1723 = mem[111:96]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1724 = n1455 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1725 = n1724 ? wdata : n1723;
  /*# prog_mem.vhdl:29:17 */
  assign n1726 = mem[127:112]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1727 = n1456 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1728 = n1727 ? wdata : n1726;
  /*# prog_mem.vhdl:29:17 */
  assign n1729 = mem[143:128]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1730 = n1457 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1731 = n1730 ? wdata : n1729;
  /*# prog_mem.vhdl:29:17 */
  assign n1732 = mem[159:144]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1733 = n1458 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1734 = n1733 ? wdata : n1732;
  /*# prog_mem.vhdl:29:17 */
  assign n1735 = mem[175:160]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1736 = n1459 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1737 = n1736 ? wdata : n1735;
  /*# prog_mem.vhdl:29:17 */
  assign n1738 = mem[191:176]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1739 = n1460 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1740 = n1739 ? wdata : n1738;
  /*# prog_mem.vhdl:29:17 */
  assign n1741 = mem[207:192]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1742 = n1461 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1743 = n1742 ? wdata : n1741;
  /*# prog_mem.vhdl:29:17 */
  assign n1744 = mem[223:208]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1745 = n1462 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1746 = n1745 ? wdata : n1744;
  /*# prog_mem.vhdl:29:17 */
  assign n1747 = mem[239:224]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1748 = n1463 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1749 = n1748 ? wdata : n1747;
  /*# prog_mem.vhdl:29:17 */
  assign n1750 = mem[255:240]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1751 = n1464 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1752 = n1751 ? wdata : n1750;
  /*# prog_mem.vhdl:29:17 */
  assign n1753 = mem[271:256]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1754 = n1465 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1755 = n1754 ? wdata : n1753;
  /*# prog_mem.vhdl:29:17 */
  assign n1756 = mem[287:272]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1757 = n1466 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1758 = n1757 ? wdata : n1756;
  /*# prog_mem.vhdl:29:17 */
  assign n1759 = mem[303:288]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1760 = n1467 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1761 = n1760 ? wdata : n1759;
  /*# prog_mem.vhdl:29:17 */
  assign n1762 = mem[319:304]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1763 = n1468 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1764 = n1763 ? wdata : n1762;
  /*# prog_mem.vhdl:29:17 */
  assign n1765 = mem[335:320]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1766 = n1469 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1767 = n1766 ? wdata : n1765;
  /*# prog_mem.vhdl:29:17 */
  assign n1768 = mem[351:336]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1769 = n1470 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1770 = n1769 ? wdata : n1768;
  /*# prog_mem.vhdl:29:17 */
  assign n1771 = mem[367:352]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1772 = n1471 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1773 = n1772 ? wdata : n1771;
  /*# prog_mem.vhdl:29:17 */
  assign n1774 = mem[383:368]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1775 = n1472 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1776 = n1775 ? wdata : n1774;
  /*# prog_mem.vhdl:29:17 */
  assign n1777 = mem[399:384]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1778 = n1473 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1779 = n1778 ? wdata : n1777;
  /*# prog_mem.vhdl:29:17 */
  assign n1780 = mem[415:400]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1781 = n1474 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1782 = n1781 ? wdata : n1780;
  /*# prog_mem.vhdl:29:17 */
  assign n1783 = mem[431:416]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1784 = n1475 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1785 = n1784 ? wdata : n1783;
  /*# prog_mem.vhdl:29:17 */
  assign n1786 = mem[447:432]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1787 = n1476 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1788 = n1787 ? wdata : n1786;
  /*# prog_mem.vhdl:29:17 */
  assign n1789 = mem[463:448]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1790 = n1477 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1791 = n1790 ? wdata : n1789;
  /*# prog_mem.vhdl:29:17 */
  assign n1792 = mem[479:464]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1793 = n1478 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1794 = n1793 ? wdata : n1792;
  /*# prog_mem.vhdl:29:17 */
  assign n1795 = mem[495:480]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1796 = n1479 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1797 = n1796 ? wdata : n1795;
  /*# prog_mem.vhdl:29:17 */
  assign n1798 = mem[511:496]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1799 = n1480 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1800 = n1799 ? wdata : n1798;
  /*# prog_mem.vhdl:29:17 */
  assign n1801 = mem[527:512]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1802 = n1481 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1803 = n1802 ? wdata : n1801;
  /*# prog_mem.vhdl:29:17 */
  assign n1804 = mem[543:528]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1805 = n1482 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1806 = n1805 ? wdata : n1804;
  /*# prog_mem.vhdl:29:17 */
  assign n1807 = mem[559:544]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1808 = n1483 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1809 = n1808 ? wdata : n1807;
  /*# prog_mem.vhdl:29:17 */
  assign n1810 = mem[575:560]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1811 = n1484 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1812 = n1811 ? wdata : n1810;
  /*# prog_mem.vhdl:29:17 */
  assign n1813 = mem[591:576]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1814 = n1485 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1815 = n1814 ? wdata : n1813;
  /*# prog_mem.vhdl:29:17 */
  assign n1816 = mem[607:592]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1817 = n1486 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1818 = n1817 ? wdata : n1816;
  /*# prog_mem.vhdl:29:17 */
  assign n1819 = mem[623:608]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1820 = n1487 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1821 = n1820 ? wdata : n1819;
  /*# prog_mem.vhdl:29:17 */
  assign n1822 = mem[639:624]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1823 = n1488 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1824 = n1823 ? wdata : n1822;
  /*# prog_mem.vhdl:29:17 */
  assign n1825 = mem[655:640]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1826 = n1489 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1827 = n1826 ? wdata : n1825;
  /*# prog_mem.vhdl:29:17 */
  assign n1828 = mem[671:656]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1829 = n1490 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1830 = n1829 ? wdata : n1828;
  /*# prog_mem.vhdl:29:17 */
  assign n1831 = mem[687:672]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1832 = n1491 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1833 = n1832 ? wdata : n1831;
  /*# prog_mem.vhdl:29:17 */
  assign n1834 = mem[703:688]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1835 = n1492 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1836 = n1835 ? wdata : n1834;
  /*# prog_mem.vhdl:29:17 */
  assign n1837 = mem[719:704]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1838 = n1493 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1839 = n1838 ? wdata : n1837;
  /*# prog_mem.vhdl:29:17 */
  assign n1840 = mem[735:720]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1841 = n1494 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1842 = n1841 ? wdata : n1840;
  /*# prog_mem.vhdl:29:17 */
  assign n1843 = mem[751:736]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1844 = n1495 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1845 = n1844 ? wdata : n1843;
  /*# prog_mem.vhdl:29:17 */
  assign n1846 = mem[767:752]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1847 = n1496 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1848 = n1847 ? wdata : n1846;
  /*# prog_mem.vhdl:29:17 */
  assign n1849 = mem[783:768]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1850 = n1497 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1851 = n1850 ? wdata : n1849;
  /*# prog_mem.vhdl:29:17 */
  assign n1852 = mem[799:784]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1853 = n1498 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1854 = n1853 ? wdata : n1852;
  /*# prog_mem.vhdl:29:17 */
  assign n1855 = mem[815:800]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1856 = n1499 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1857 = n1856 ? wdata : n1855;
  /*# prog_mem.vhdl:29:17 */
  assign n1858 = mem[831:816]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1859 = n1500 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1860 = n1859 ? wdata : n1858;
  /*# prog_mem.vhdl:29:17 */
  assign n1861 = mem[847:832]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1862 = n1501 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1863 = n1862 ? wdata : n1861;
  /*# prog_mem.vhdl:29:17 */
  assign n1864 = mem[863:848]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1865 = n1502 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1866 = n1865 ? wdata : n1864;
  /*# prog_mem.vhdl:29:17 */
  assign n1867 = mem[879:864]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1868 = n1503 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1869 = n1868 ? wdata : n1867;
  /*# prog_mem.vhdl:29:17 */
  assign n1870 = mem[895:880]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1871 = n1504 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1872 = n1871 ? wdata : n1870;
  /*# prog_mem.vhdl:29:17 */
  assign n1873 = mem[911:896]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1874 = n1505 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1875 = n1874 ? wdata : n1873;
  /*# prog_mem.vhdl:29:17 */
  assign n1876 = mem[927:912]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1877 = n1506 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1878 = n1877 ? wdata : n1876;
  /*# prog_mem.vhdl:29:17 */
  assign n1879 = mem[943:928]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1880 = n1507 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1881 = n1880 ? wdata : n1879;
  /*# prog_mem.vhdl:29:17 */
  assign n1882 = mem[959:944]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1883 = n1508 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1884 = n1883 ? wdata : n1882;
  /*# prog_mem.vhdl:29:17 */
  assign n1885 = mem[975:960]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1886 = n1509 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1887 = n1886 ? wdata : n1885;
  /*# prog_mem.vhdl:29:17 */
  assign n1888 = mem[991:976]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1889 = n1510 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1890 = n1889 ? wdata : n1888;
  /*# prog_mem.vhdl:29:17 */
  assign n1891 = mem[1007:992]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1892 = n1511 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1893 = n1892 ? wdata : n1891;
  /*# prog_mem.vhdl:29:17 */
  assign n1894 = mem[1023:1008]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1895 = n1512 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1896 = n1895 ? wdata : n1894;
  /*# prog_mem.vhdl:29:17 */
  assign n1897 = mem[1039:1024]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1898 = n1513 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1899 = n1898 ? wdata : n1897;
  /*# prog_mem.vhdl:29:17 */
  assign n1900 = mem[1055:1040]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1901 = n1514 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1902 = n1901 ? wdata : n1900;
  /*# prog_mem.vhdl:29:17 */
  assign n1903 = mem[1071:1056]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1904 = n1515 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1905 = n1904 ? wdata : n1903;
  /*# prog_mem.vhdl:29:17 */
  assign n1906 = mem[1087:1072]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1907 = n1516 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1908 = n1907 ? wdata : n1906;
  /*# prog_mem.vhdl:29:17 */
  assign n1909 = mem[1103:1088]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1910 = n1517 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1911 = n1910 ? wdata : n1909;
  /*# prog_mem.vhdl:29:17 */
  assign n1912 = mem[1119:1104]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1913 = n1518 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1914 = n1913 ? wdata : n1912;
  /*# prog_mem.vhdl:29:17 */
  assign n1915 = mem[1135:1120]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1916 = n1519 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1917 = n1916 ? wdata : n1915;
  /*# prog_mem.vhdl:29:17 */
  assign n1918 = mem[1151:1136]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1919 = n1520 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1920 = n1919 ? wdata : n1918;
  /*# prog_mem.vhdl:29:17 */
  assign n1921 = mem[1167:1152]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1922 = n1521 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1923 = n1922 ? wdata : n1921;
  /*# prog_mem.vhdl:29:17 */
  assign n1924 = mem[1183:1168]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1925 = n1522 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1926 = n1925 ? wdata : n1924;
  /*# prog_mem.vhdl:29:17 */
  assign n1927 = mem[1199:1184]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1928 = n1523 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1929 = n1928 ? wdata : n1927;
  /*# prog_mem.vhdl:29:17 */
  assign n1930 = mem[1215:1200]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1931 = n1524 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1932 = n1931 ? wdata : n1930;
  /*# prog_mem.vhdl:29:17 */
  assign n1933 = mem[1231:1216]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1934 = n1525 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1935 = n1934 ? wdata : n1933;
  /*# prog_mem.vhdl:29:17 */
  assign n1936 = mem[1247:1232]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1937 = n1526 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1938 = n1937 ? wdata : n1936;
  /*# prog_mem.vhdl:29:17 */
  assign n1939 = mem[1263:1248]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1940 = n1527 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1941 = n1940 ? wdata : n1939;
  /*# prog_mem.vhdl:29:17 */
  assign n1942 = mem[1279:1264]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1943 = n1528 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1944 = n1943 ? wdata : n1942;
  /*# prog_mem.vhdl:29:17 */
  assign n1945 = mem[1295:1280]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1946 = n1529 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1947 = n1946 ? wdata : n1945;
  /*# prog_mem.vhdl:29:17 */
  assign n1948 = mem[1311:1296]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1949 = n1530 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1950 = n1949 ? wdata : n1948;
  /*# prog_mem.vhdl:29:17 */
  assign n1951 = mem[1327:1312]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1952 = n1531 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1953 = n1952 ? wdata : n1951;
  /*# prog_mem.vhdl:29:17 */
  assign n1954 = mem[1343:1328]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1955 = n1532 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1956 = n1955 ? wdata : n1954;
  /*# prog_mem.vhdl:29:17 */
  assign n1957 = mem[1359:1344]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1958 = n1533 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1959 = n1958 ? wdata : n1957;
  /*# prog_mem.vhdl:29:17 */
  assign n1960 = mem[1375:1360]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1961 = n1534 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1962 = n1961 ? wdata : n1960;
  /*# prog_mem.vhdl:29:17 */
  assign n1963 = mem[1391:1376]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1964 = n1535 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1965 = n1964 ? wdata : n1963;
  /*# prog_mem.vhdl:29:17 */
  assign n1966 = mem[1407:1392]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1967 = n1536 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1968 = n1967 ? wdata : n1966;
  /*# prog_mem.vhdl:29:17 */
  assign n1969 = mem[1423:1408]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1970 = n1537 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1971 = n1970 ? wdata : n1969;
  /*# prog_mem.vhdl:29:17 */
  assign n1972 = mem[1439:1424]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1973 = n1538 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1974 = n1973 ? wdata : n1972;
  /*# prog_mem.vhdl:29:17 */
  assign n1975 = mem[1455:1440]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1976 = n1539 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1977 = n1976 ? wdata : n1975;
  /*# prog_mem.vhdl:29:17 */
  assign n1978 = mem[1471:1456]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1979 = n1540 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1980 = n1979 ? wdata : n1978;
  /*# prog_mem.vhdl:29:17 */
  assign n1981 = mem[1487:1472]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1982 = n1541 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1983 = n1982 ? wdata : n1981;
  /*# prog_mem.vhdl:29:17 */
  assign n1984 = mem[1503:1488]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1985 = n1542 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1986 = n1985 ? wdata : n1984;
  /*# prog_mem.vhdl:29:17 */
  assign n1987 = mem[1519:1504]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1988 = n1543 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1989 = n1988 ? wdata : n1987;
  /*# prog_mem.vhdl:29:17 */
  assign n1990 = mem[1535:1520]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1991 = n1544 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1992 = n1991 ? wdata : n1990;
  /*# prog_mem.vhdl:29:17 */
  assign n1993 = mem[1551:1536]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1994 = n1545 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1995 = n1994 ? wdata : n1993;
  /*# prog_mem.vhdl:29:17 */
  assign n1996 = mem[1567:1552]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n1997 = n1546 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n1998 = n1997 ? wdata : n1996;
  /*# prog_mem.vhdl:29:17 */
  assign n1999 = mem[1583:1568]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2000 = n1547 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2001 = n2000 ? wdata : n1999;
  /*# prog_mem.vhdl:29:17 */
  assign n2002 = mem[1599:1584]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2003 = n1548 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2004 = n2003 ? wdata : n2002;
  /*# prog_mem.vhdl:29:17 */
  assign n2005 = mem[1615:1600]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2006 = n1549 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2007 = n2006 ? wdata : n2005;
  /*# prog_mem.vhdl:29:17 */
  assign n2008 = mem[1631:1616]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2009 = n1550 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2010 = n2009 ? wdata : n2008;
  /*# prog_mem.vhdl:29:17 */
  assign n2011 = mem[1647:1632]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2012 = n1551 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2013 = n2012 ? wdata : n2011;
  /*# prog_mem.vhdl:29:17 */
  assign n2014 = mem[1663:1648]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2015 = n1552 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2016 = n2015 ? wdata : n2014;
  /*# prog_mem.vhdl:29:17 */
  assign n2017 = mem[1679:1664]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2018 = n1553 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2019 = n2018 ? wdata : n2017;
  /*# prog_mem.vhdl:29:17 */
  assign n2020 = mem[1695:1680]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2021 = n1554 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2022 = n2021 ? wdata : n2020;
  /*# prog_mem.vhdl:29:17 */
  assign n2023 = mem[1711:1696]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2024 = n1555 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2025 = n2024 ? wdata : n2023;
  /*# prog_mem.vhdl:29:17 */
  assign n2026 = mem[1727:1712]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2027 = n1556 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2028 = n2027 ? wdata : n2026;
  /*# prog_mem.vhdl:29:17 */
  assign n2029 = mem[1743:1728]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2030 = n1557 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2031 = n2030 ? wdata : n2029;
  /*# prog_mem.vhdl:29:17 */
  assign n2032 = mem[1759:1744]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2033 = n1558 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2034 = n2033 ? wdata : n2032;
  /*# prog_mem.vhdl:29:17 */
  assign n2035 = mem[1775:1760]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2036 = n1559 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2037 = n2036 ? wdata : n2035;
  /*# prog_mem.vhdl:29:17 */
  assign n2038 = mem[1791:1776]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2039 = n1560 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2040 = n2039 ? wdata : n2038;
  /*# prog_mem.vhdl:29:17 */
  assign n2041 = mem[1807:1792]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2042 = n1561 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2043 = n2042 ? wdata : n2041;
  /*# prog_mem.vhdl:29:17 */
  assign n2044 = mem[1823:1808]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2045 = n1562 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2046 = n2045 ? wdata : n2044;
  /*# prog_mem.vhdl:29:17 */
  assign n2047 = mem[1839:1824]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2048 = n1563 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2049 = n2048 ? wdata : n2047;
  /*# prog_mem.vhdl:29:17 */
  assign n2050 = mem[1855:1840]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2051 = n1564 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2052 = n2051 ? wdata : n2050;
  /*# prog_mem.vhdl:29:17 */
  assign n2053 = mem[1871:1856]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2054 = n1565 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2055 = n2054 ? wdata : n2053;
  /*# prog_mem.vhdl:29:17 */
  assign n2056 = mem[1887:1872]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2057 = n1566 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2058 = n2057 ? wdata : n2056;
  /*# prog_mem.vhdl:29:17 */
  assign n2059 = mem[1903:1888]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2060 = n1567 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2061 = n2060 ? wdata : n2059;
  /*# prog_mem.vhdl:29:17 */
  assign n2062 = mem[1919:1904]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2063 = n1568 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2064 = n2063 ? wdata : n2062;
  /*# prog_mem.vhdl:29:17 */
  assign n2065 = mem[1935:1920]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2066 = n1569 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2067 = n2066 ? wdata : n2065;
  /*# prog_mem.vhdl:29:17 */
  assign n2068 = mem[1951:1936]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2069 = n1570 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2070 = n2069 ? wdata : n2068;
  /*# prog_mem.vhdl:29:17 */
  assign n2071 = mem[1967:1952]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2072 = n1571 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2073 = n2072 ? wdata : n2071;
  /*# prog_mem.vhdl:29:17 */
  assign n2074 = mem[1983:1968]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2075 = n1572 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2076 = n2075 ? wdata : n2074;
  /*# prog_mem.vhdl:29:17 */
  assign n2077 = mem[1999:1984]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2078 = n1573 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2079 = n2078 ? wdata : n2077;
  /*# prog_mem.vhdl:29:17 */
  assign n2080 = mem[2015:2000]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2081 = n1574 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2082 = n2081 ? wdata : n2080;
  /*# prog_mem.vhdl:29:17 */
  assign n2083 = mem[2031:2016]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2084 = n1575 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2085 = n2084 ? wdata : n2083;
  /*# prog_mem.vhdl:29:17 */
  assign n2086 = mem[2047:2032]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2087 = n1576 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2088 = n2087 ? wdata : n2086;
  /*# prog_mem.vhdl:29:17 */
  assign n2089 = mem[2063:2048]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2090 = n1577 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2091 = n2090 ? wdata : n2089;
  /*# prog_mem.vhdl:29:17 */
  assign n2092 = mem[2079:2064]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2093 = n1578 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2094 = n2093 ? wdata : n2092;
  /*# prog_mem.vhdl:29:17 */
  assign n2095 = mem[2095:2080]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2096 = n1579 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2097 = n2096 ? wdata : n2095;
  /*# prog_mem.vhdl:29:17 */
  assign n2098 = mem[2111:2096]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2099 = n1580 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2100 = n2099 ? wdata : n2098;
  /*# prog_mem.vhdl:29:17 */
  assign n2101 = mem[2127:2112]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2102 = n1581 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2103 = n2102 ? wdata : n2101;
  /*# prog_mem.vhdl:29:17 */
  assign n2104 = mem[2143:2128]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2105 = n1582 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2106 = n2105 ? wdata : n2104;
  /*# prog_mem.vhdl:29:17 */
  assign n2107 = mem[2159:2144]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2108 = n1583 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2109 = n2108 ? wdata : n2107;
  /*# prog_mem.vhdl:29:17 */
  assign n2110 = mem[2175:2160]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2111 = n1584 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2112 = n2111 ? wdata : n2110;
  /*# prog_mem.vhdl:29:17 */
  assign n2113 = mem[2191:2176]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2114 = n1585 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2115 = n2114 ? wdata : n2113;
  /*# prog_mem.vhdl:29:17 */
  assign n2116 = mem[2207:2192]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2117 = n1586 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2118 = n2117 ? wdata : n2116;
  /*# prog_mem.vhdl:29:17 */
  assign n2119 = mem[2223:2208]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2120 = n1587 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2121 = n2120 ? wdata : n2119;
  /*# prog_mem.vhdl:29:17 */
  assign n2122 = mem[2239:2224]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2123 = n1588 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2124 = n2123 ? wdata : n2122;
  /*# prog_mem.vhdl:29:17 */
  assign n2125 = mem[2255:2240]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2126 = n1589 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2127 = n2126 ? wdata : n2125;
  /*# prog_mem.vhdl:29:17 */
  assign n2128 = mem[2271:2256]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2129 = n1590 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2130 = n2129 ? wdata : n2128;
  /*# prog_mem.vhdl:29:17 */
  assign n2131 = mem[2287:2272]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2132 = n1591 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2133 = n2132 ? wdata : n2131;
  /*# prog_mem.vhdl:29:17 */
  assign n2134 = mem[2303:2288]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2135 = n1592 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2136 = n2135 ? wdata : n2134;
  /*# prog_mem.vhdl:29:17 */
  assign n2137 = mem[2319:2304]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2138 = n1593 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2139 = n2138 ? wdata : n2137;
  /*# prog_mem.vhdl:29:17 */
  assign n2140 = mem[2335:2320]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2141 = n1594 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2142 = n2141 ? wdata : n2140;
  /*# prog_mem.vhdl:29:17 */
  assign n2143 = mem[2351:2336]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2144 = n1595 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2145 = n2144 ? wdata : n2143;
  /*# prog_mem.vhdl:29:17 */
  assign n2146 = mem[2367:2352]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2147 = n1596 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2148 = n2147 ? wdata : n2146;
  /*# prog_mem.vhdl:29:17 */
  assign n2149 = mem[2383:2368]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2150 = n1597 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2151 = n2150 ? wdata : n2149;
  /*# prog_mem.vhdl:29:17 */
  assign n2152 = mem[2399:2384]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2153 = n1598 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2154 = n2153 ? wdata : n2152;
  /*# prog_mem.vhdl:29:17 */
  assign n2155 = mem[2415:2400]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2156 = n1599 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2157 = n2156 ? wdata : n2155;
  /*# prog_mem.vhdl:29:17 */
  assign n2158 = mem[2431:2416]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2159 = n1600 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2160 = n2159 ? wdata : n2158;
  /*# prog_mem.vhdl:29:17 */
  assign n2161 = mem[2447:2432]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2162 = n1601 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2163 = n2162 ? wdata : n2161;
  /*# prog_mem.vhdl:29:17 */
  assign n2164 = mem[2463:2448]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2165 = n1602 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2166 = n2165 ? wdata : n2164;
  /*# prog_mem.vhdl:29:17 */
  assign n2167 = mem[2479:2464]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2168 = n1603 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2169 = n2168 ? wdata : n2167;
  /*# prog_mem.vhdl:29:17 */
  assign n2170 = mem[2495:2480]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2171 = n1604 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2172 = n2171 ? wdata : n2170;
  /*# prog_mem.vhdl:29:17 */
  assign n2173 = mem[2511:2496]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2174 = n1605 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2175 = n2174 ? wdata : n2173;
  /*# prog_mem.vhdl:29:17 */
  assign n2176 = mem[2527:2512]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2177 = n1606 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2178 = n2177 ? wdata : n2176;
  /*# prog_mem.vhdl:29:17 */
  assign n2179 = mem[2543:2528]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2180 = n1607 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2181 = n2180 ? wdata : n2179;
  /*# prog_mem.vhdl:29:17 */
  assign n2182 = mem[2559:2544]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2183 = n1608 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2184 = n2183 ? wdata : n2182;
  /*# prog_mem.vhdl:29:17 */
  assign n2185 = mem[2575:2560]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2186 = n1609 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2187 = n2186 ? wdata : n2185;
  /*# prog_mem.vhdl:29:17 */
  assign n2188 = mem[2591:2576]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2189 = n1610 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2190 = n2189 ? wdata : n2188;
  /*# prog_mem.vhdl:29:17 */
  assign n2191 = mem[2607:2592]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2192 = n1611 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2193 = n2192 ? wdata : n2191;
  /*# prog_mem.vhdl:29:17 */
  assign n2194 = mem[2623:2608]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2195 = n1612 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2196 = n2195 ? wdata : n2194;
  /*# prog_mem.vhdl:29:17 */
  assign n2197 = mem[2639:2624]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2198 = n1613 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2199 = n2198 ? wdata : n2197;
  /*# prog_mem.vhdl:29:17 */
  assign n2200 = mem[2655:2640]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2201 = n1614 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2202 = n2201 ? wdata : n2200;
  /*# prog_mem.vhdl:29:17 */
  assign n2203 = mem[2671:2656]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2204 = n1615 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2205 = n2204 ? wdata : n2203;
  /*# prog_mem.vhdl:29:17 */
  assign n2206 = mem[2687:2672]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2207 = n1616 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2208 = n2207 ? wdata : n2206;
  /*# prog_mem.vhdl:29:17 */
  assign n2209 = mem[2703:2688]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2210 = n1617 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2211 = n2210 ? wdata : n2209;
  /*# prog_mem.vhdl:29:17 */
  assign n2212 = mem[2719:2704]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2213 = n1618 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2214 = n2213 ? wdata : n2212;
  /*# prog_mem.vhdl:29:17 */
  assign n2215 = mem[2735:2720]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2216 = n1619 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2217 = n2216 ? wdata : n2215;
  /*# prog_mem.vhdl:29:17 */
  assign n2218 = mem[2751:2736]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2219 = n1620 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2220 = n2219 ? wdata : n2218;
  /*# prog_mem.vhdl:29:17 */
  assign n2221 = mem[2767:2752]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2222 = n1621 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2223 = n2222 ? wdata : n2221;
  /*# prog_mem.vhdl:29:17 */
  assign n2224 = mem[2783:2768]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2225 = n1622 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2226 = n2225 ? wdata : n2224;
  /*# prog_mem.vhdl:29:17 */
  assign n2227 = mem[2799:2784]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2228 = n1623 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2229 = n2228 ? wdata : n2227;
  /*# prog_mem.vhdl:29:17 */
  assign n2230 = mem[2815:2800]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2231 = n1624 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2232 = n2231 ? wdata : n2230;
  /*# prog_mem.vhdl:29:17 */
  assign n2233 = mem[2831:2816]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2234 = n1625 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2235 = n2234 ? wdata : n2233;
  /*# prog_mem.vhdl:29:17 */
  assign n2236 = mem[2847:2832]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2237 = n1626 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2238 = n2237 ? wdata : n2236;
  /*# prog_mem.vhdl:29:17 */
  assign n2239 = mem[2863:2848]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2240 = n1627 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2241 = n2240 ? wdata : n2239;
  /*# prog_mem.vhdl:29:17 */
  assign n2242 = mem[2879:2864]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2243 = n1628 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2244 = n2243 ? wdata : n2242;
  /*# prog_mem.vhdl:29:17 */
  assign n2245 = mem[2895:2880]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2246 = n1629 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2247 = n2246 ? wdata : n2245;
  /*# prog_mem.vhdl:29:17 */
  assign n2248 = mem[2911:2896]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2249 = n1630 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2250 = n2249 ? wdata : n2248;
  /*# prog_mem.vhdl:29:17 */
  assign n2251 = mem[2927:2912]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2252 = n1631 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2253 = n2252 ? wdata : n2251;
  /*# prog_mem.vhdl:29:17 */
  assign n2254 = mem[2943:2928]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2255 = n1632 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2256 = n2255 ? wdata : n2254;
  /*# prog_mem.vhdl:29:17 */
  assign n2257 = mem[2959:2944]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2258 = n1633 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2259 = n2258 ? wdata : n2257;
  /*# prog_mem.vhdl:29:17 */
  assign n2260 = mem[2975:2960]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2261 = n1634 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2262 = n2261 ? wdata : n2260;
  /*# prog_mem.vhdl:29:17 */
  assign n2263 = mem[2991:2976]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2264 = n1635 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2265 = n2264 ? wdata : n2263;
  /*# prog_mem.vhdl:29:17 */
  assign n2266 = mem[3007:2992]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2267 = n1636 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2268 = n2267 ? wdata : n2266;
  /*# prog_mem.vhdl:29:17 */
  assign n2269 = mem[3023:3008]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2270 = n1637 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2271 = n2270 ? wdata : n2269;
  /*# prog_mem.vhdl:29:17 */
  assign n2272 = mem[3039:3024]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2273 = n1638 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2274 = n2273 ? wdata : n2272;
  /*# prog_mem.vhdl:29:17 */
  assign n2275 = mem[3055:3040]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2276 = n1639 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2277 = n2276 ? wdata : n2275;
  /*# prog_mem.vhdl:29:17 */
  assign n2278 = mem[3071:3056]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2279 = n1640 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2280 = n2279 ? wdata : n2278;
  /*# prog_mem.vhdl:29:17 */
  assign n2281 = mem[3087:3072]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2282 = n1641 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2283 = n2282 ? wdata : n2281;
  /*# prog_mem.vhdl:29:17 */
  assign n2284 = mem[3103:3088]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2285 = n1642 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2286 = n2285 ? wdata : n2284;
  /*# prog_mem.vhdl:29:17 */
  assign n2287 = mem[3119:3104]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2288 = n1643 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2289 = n2288 ? wdata : n2287;
  /*# prog_mem.vhdl:29:17 */
  assign n2290 = mem[3135:3120]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2291 = n1644 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2292 = n2291 ? wdata : n2290;
  /*# prog_mem.vhdl:29:17 */
  assign n2293 = mem[3151:3136]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2294 = n1645 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2295 = n2294 ? wdata : n2293;
  /*# prog_mem.vhdl:29:17 */
  assign n2296 = mem[3167:3152]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2297 = n1646 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2298 = n2297 ? wdata : n2296;
  /*# prog_mem.vhdl:29:17 */
  assign n2299 = mem[3183:3168]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2300 = n1647 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2301 = n2300 ? wdata : n2299;
  /*# prog_mem.vhdl:29:17 */
  assign n2302 = mem[3199:3184]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2303 = n1648 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2304 = n2303 ? wdata : n2302;
  /*# prog_mem.vhdl:29:17 */
  assign n2305 = mem[3215:3200]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2306 = n1649 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2307 = n2306 ? wdata : n2305;
  /*# prog_mem.vhdl:29:17 */
  assign n2308 = mem[3231:3216]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2309 = n1650 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2310 = n2309 ? wdata : n2308;
  /*# prog_mem.vhdl:29:17 */
  assign n2311 = mem[3247:3232]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2312 = n1651 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2313 = n2312 ? wdata : n2311;
  /*# prog_mem.vhdl:29:17 */
  assign n2314 = mem[3263:3248]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2315 = n1652 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2316 = n2315 ? wdata : n2314;
  /*# prog_mem.vhdl:29:17 */
  assign n2317 = mem[3279:3264]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2318 = n1653 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2319 = n2318 ? wdata : n2317;
  /*# prog_mem.vhdl:29:17 */
  assign n2320 = mem[3295:3280]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2321 = n1654 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2322 = n2321 ? wdata : n2320;
  /*# prog_mem.vhdl:29:17 */
  assign n2323 = mem[3311:3296]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2324 = n1655 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2325 = n2324 ? wdata : n2323;
  /*# prog_mem.vhdl:29:17 */
  assign n2326 = mem[3327:3312]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2327 = n1656 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2328 = n2327 ? wdata : n2326;
  /*# prog_mem.vhdl:29:17 */
  assign n2329 = mem[3343:3328]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2330 = n1657 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2331 = n2330 ? wdata : n2329;
  /*# prog_mem.vhdl:29:17 */
  assign n2332 = mem[3359:3344]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2333 = n1658 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2334 = n2333 ? wdata : n2332;
  /*# prog_mem.vhdl:29:17 */
  assign n2335 = mem[3375:3360]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2336 = n1659 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2337 = n2336 ? wdata : n2335;
  /*# prog_mem.vhdl:29:17 */
  assign n2338 = mem[3391:3376]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2339 = n1660 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2340 = n2339 ? wdata : n2338;
  /*# prog_mem.vhdl:29:17 */
  assign n2341 = mem[3407:3392]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2342 = n1661 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2343 = n2342 ? wdata : n2341;
  /*# prog_mem.vhdl:29:17 */
  assign n2344 = mem[3423:3408]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2345 = n1662 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2346 = n2345 ? wdata : n2344;
  /*# prog_mem.vhdl:29:17 */
  assign n2347 = mem[3439:3424]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2348 = n1663 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2349 = n2348 ? wdata : n2347;
  /*# prog_mem.vhdl:29:17 */
  assign n2350 = mem[3455:3440]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2351 = n1664 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2352 = n2351 ? wdata : n2350;
  /*# prog_mem.vhdl:29:17 */
  assign n2353 = mem[3471:3456]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2354 = n1665 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2355 = n2354 ? wdata : n2353;
  /*# prog_mem.vhdl:29:17 */
  assign n2356 = mem[3487:3472]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2357 = n1666 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2358 = n2357 ? wdata : n2356;
  /*# prog_mem.vhdl:29:17 */
  assign n2359 = mem[3503:3488]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2360 = n1667 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2361 = n2360 ? wdata : n2359;
  /*# prog_mem.vhdl:29:17 */
  assign n2362 = mem[3519:3504]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2363 = n1668 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2364 = n2363 ? wdata : n2362;
  /*# prog_mem.vhdl:29:17 */
  assign n2365 = mem[3535:3520]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2366 = n1669 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2367 = n2366 ? wdata : n2365;
  /*# prog_mem.vhdl:29:17 */
  assign n2368 = mem[3551:3536]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2369 = n1670 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2370 = n2369 ? wdata : n2368;
  /*# prog_mem.vhdl:29:17 */
  assign n2371 = mem[3567:3552]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2372 = n1671 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2373 = n2372 ? wdata : n2371;
  /*# prog_mem.vhdl:29:17 */
  assign n2374 = mem[3583:3568]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2375 = n1672 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2376 = n2375 ? wdata : n2374;
  /*# prog_mem.vhdl:29:17 */
  assign n2377 = mem[3599:3584]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2378 = n1673 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2379 = n2378 ? wdata : n2377;
  /*# prog_mem.vhdl:29:17 */
  assign n2380 = mem[3615:3600]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2381 = n1674 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2382 = n2381 ? wdata : n2380;
  /*# prog_mem.vhdl:29:17 */
  assign n2383 = mem[3631:3616]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2384 = n1675 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2385 = n2384 ? wdata : n2383;
  /*# prog_mem.vhdl:29:17 */
  assign n2386 = mem[3647:3632]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2387 = n1676 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2388 = n2387 ? wdata : n2386;
  /*# prog_mem.vhdl:29:17 */
  assign n2389 = mem[3663:3648]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2390 = n1677 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2391 = n2390 ? wdata : n2389;
  /*# prog_mem.vhdl:29:17 */
  assign n2392 = mem[3679:3664]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2393 = n1678 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2394 = n2393 ? wdata : n2392;
  /*# prog_mem.vhdl:29:17 */
  assign n2395 = mem[3695:3680]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2396 = n1679 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2397 = n2396 ? wdata : n2395;
  /*# prog_mem.vhdl:29:17 */
  assign n2398 = mem[3711:3696]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2399 = n1680 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2400 = n2399 ? wdata : n2398;
  /*# prog_mem.vhdl:29:17 */
  assign n2401 = mem[3727:3712]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2402 = n1681 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2403 = n2402 ? wdata : n2401;
  /*# prog_mem.vhdl:29:17 */
  assign n2404 = mem[3743:3728]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2405 = n1682 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2406 = n2405 ? wdata : n2404;
  /*# prog_mem.vhdl:29:17 */
  assign n2407 = mem[3759:3744]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2408 = n1683 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2409 = n2408 ? wdata : n2407;
  /*# prog_mem.vhdl:29:17 */
  assign n2410 = mem[3775:3760]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2411 = n1684 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2412 = n2411 ? wdata : n2410;
  /*# prog_mem.vhdl:29:17 */
  assign n2413 = mem[3791:3776]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2414 = n1685 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2415 = n2414 ? wdata : n2413;
  /*# prog_mem.vhdl:29:17 */
  assign n2416 = mem[3807:3792]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2417 = n1686 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2418 = n2417 ? wdata : n2416;
  /*# prog_mem.vhdl:29:17 */
  assign n2419 = mem[3823:3808]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2420 = n1687 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2421 = n2420 ? wdata : n2419;
  /*# prog_mem.vhdl:29:17 */
  assign n2422 = mem[3839:3824]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2423 = n1688 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2424 = n2423 ? wdata : n2422;
  /*# prog_mem.vhdl:29:17 */
  assign n2425 = mem[3855:3840]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2426 = n1689 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2427 = n2426 ? wdata : n2425;
  /*# prog_mem.vhdl:29:17 */
  assign n2428 = mem[3871:3856]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2429 = n1690 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2430 = n2429 ? wdata : n2428;
  /*# prog_mem.vhdl:29:17 */
  assign n2431 = mem[3887:3872]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2432 = n1691 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2433 = n2432 ? wdata : n2431;
  /*# prog_mem.vhdl:29:17 */
  assign n2434 = mem[3903:3888]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2435 = n1692 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2436 = n2435 ? wdata : n2434;
  /*# prog_mem.vhdl:29:17 */
  assign n2437 = mem[3919:3904]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2438 = n1693 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2439 = n2438 ? wdata : n2437;
  /*# prog_mem.vhdl:29:17 */
  assign n2440 = mem[3935:3920]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2441 = n1694 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2442 = n2441 ? wdata : n2440;
  /*# prog_mem.vhdl:29:17 */
  assign n2443 = mem[3951:3936]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2444 = n1695 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2445 = n2444 ? wdata : n2443;
  /*# prog_mem.vhdl:29:17 */
  assign n2446 = mem[3967:3952]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2447 = n1696 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2448 = n2447 ? wdata : n2446;
  /*# prog_mem.vhdl:29:17 */
  assign n2449 = mem[3983:3968]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2450 = n1697 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2451 = n2450 ? wdata : n2449;
  /*# prog_mem.vhdl:29:17 */
  assign n2452 = mem[3999:3984]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2453 = n1698 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2454 = n2453 ? wdata : n2452;
  /*# prog_mem.vhdl:29:17 */
  assign n2455 = mem[4015:4000]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2456 = n1699 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2457 = n2456 ? wdata : n2455;
  /*# prog_mem.vhdl:29:17 */
  assign n2458 = mem[4031:4016]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2459 = n1700 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2460 = n2459 ? wdata : n2458;
  /*# prog_mem.vhdl:29:17 */
  assign n2461 = mem[4047:4032]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2462 = n1701 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2463 = n2462 ? wdata : n2461;
  /*# prog_mem.vhdl:29:17 */
  assign n2464 = mem[4063:4048]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2465 = n1702 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2466 = n2465 ? wdata : n2464;
  /*# prog_mem.vhdl:29:17 */
  assign n2467 = mem[4079:4064]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2468 = n1703 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2469 = n2468 ? wdata : n2467;
  /*# prog_mem.vhdl:29:17 */
  assign n2470 = mem[4095:4080]; // extract
  /*# prog_mem.vhdl:29:17 */
  assign n2471 = n1704 & we;
  /*# prog_mem.vhdl:29:17 */
  assign n2472 = n2471 ? wdata : n2470;
  /*# prog_mem.vhdl:29:17 */
  assign n2473 = {n2472, n2469, n2466, n2463, n2460, n2457, n2454, n2451, n2448, n2445, n2442, n2439, n2436, n2433, n2430, n2427, n2424, n2421, n2418, n2415, n2412, n2409, n2406, n2403, n2400, n2397, n2394, n2391, n2388, n2385, n2382, n2379, n2376, n2373, n2370, n2367, n2364, n2361, n2358, n2355, n2352, n2349, n2346, n2343, n2340, n2337, n2334, n2331, n2328, n2325, n2322, n2319, n2316, n2313, n2310, n2307, n2304, n2301, n2298, n2295, n2292, n2289, n2286, n2283, n2280, n2277, n2274, n2271, n2268, n2265, n2262, n2259, n2256, n2253, n2250, n2247, n2244, n2241, n2238, n2235, n2232, n2229, n2226, n2223, n2220, n2217, n2214, n2211, n2208, n2205, n2202, n2199, n2196, n2193, n2190, n2187, n2184, n2181, n2178, n2175, n2172, n2169, n2166, n2163, n2160, n2157, n2154, n2151, n2148, n2145, n2142, n2139, n2136, n2133, n2130, n2127, n2124, n2121, n2118, n2115, n2112, n2109, n2106, n2103, n2100, n2097, n2094, n2091, n2088, n2085, n2082, n2079, n2076, n2073, n2070, n2067, n2064, n2061, n2058, n2055, n2052, n2049, n2046, n2043, n2040, n2037, n2034, n2031, n2028, n2025, n2022, n2019, n2016, n2013, n2010, n2007, n2004, n2001, n1998, n1995, n1992, n1989, n1986, n1983, n1980, n1977, n1974, n1971, n1968, n1965, n1962, n1959, n1956, n1953, n1950, n1947, n1944, n1941, n1938, n1935, n1932, n1929, n1926, n1923, n1920, n1917, n1914, n1911, n1908, n1905, n1902, n1899, n1896, n1893, n1890, n1887, n1884, n1881, n1878, n1875, n1872, n1869, n1866, n1863, n1860, n1857, n1854, n1851, n1848, n1845, n1842, n1839, n1836, n1833, n1830, n1827, n1824, n1821, n1818, n1815, n1812, n1809, n1806, n1803, n1800, n1797, n1794, n1791, n1788, n1785, n1782, n1779, n1776, n1773, n1770, n1767, n1764, n1761, n1758, n1755, n1752, n1749, n1746, n1743, n1740, n1737, n1734, n1731, n1728, n1725, n1722, n1719, n1716, n1713, n1710, n1707};
endmodule

module host_spi_Brtl
  (input  clk,
   input  rst_n,
   input  sck,
   input  mosi,
   input  cs_n,
   output miso,
   output [15:0] bus_addr,
   output [15:0] bus_wdat,
   output bus_we,
   output bus_re,
   input  [15:0] bus_rdat);
  wire [2:0] sck_s;
  wire [2:0] mosi_s;
  wire [2:0] cs_s;
  wire [5:0] bits;
  wire [15:0] sh_in;
  wire [15:0] sh_out;
  wire rd;
  wire [15:0] addr;
  wire [2:0] fetch;
  wire [15:0] word;
  wire we;
  wire re;
  wire n976;
  wire [1:0] n983;
  wire [2:0] n984;
  wire [1:0] n985;
  wire [2:0] n986;
  wire [1:0] n987;
  wire [2:0] n988;
  wire [1:0] n989;
  wire [2:0] n990;
  wire n991;
  wire [15:0] n994;
  wire [15:0] n995;
  wire n996;
  wire n997;
  wire n998;
  wire n999;
  wire n1000;
  wire n1001;
  wire n1002;
  wire n1003;
  wire n1004;
  wire n1005;
  wire n1006;
  wire [14:0] n1007;
  wire n1008;
  wire [15:0] n1009;
  wire [5:0] n1011;
  wire [30:0] n1012;
  wire n1013;
  wire n1015;
  wire [7:0] n1016;
  wire n1018;
  wire [7:0] n1019;
  wire n1021;
  wire n1022;
  wire [15:0] n1023;
  wire [5:0] n1025;
  wire n1028;
  wire n1030;
  wire n1032;
  wire [4:0] n1033;
  reg [15:0] n1034;
  reg [5:0] n1036;
  reg n1037;
  wire [7:0] n1038;
  reg [7:0] n1039;
  wire [7:0] n1040;
  reg [7:0] n1041;
  reg n1043;
  reg n1045;
  wire [30:0] n1046;
  wire n1048;
  wire n1049;
  wire [15:0] n1051;
  wire [14:0] n1052;
  wire [15:0] n1054;
  wire [15:0] n1055;
  wire [15:0] n1056;
  wire n1059;
  wire [15:0] n1060;
  wire n1061;
  wire n1063;
  wire [15:0] n1064;
  wire [5:0] n1065;
  wire [15:0] n1066;
  wire [15:0] n1067;
  wire n1068;
  wire [15:0] n1069;
  wire [15:0] n1070;
  wire n1072;
  wire n1073;
  wire [15:0] n1075;
  wire [5:0] n1077;
  wire [15:0] n1078;
  wire [15:0] n1080;
  wire n1082;
  wire [15:0] n1083;
  wire n1085;
  wire n1088;
  reg [15:0] n1108;
  reg [2:0] n1109;
  reg [2:0] n1110;
  reg [2:0] n1111;
  reg [5:0] n1112;
  reg [15:0] n1113;
  reg [15:0] n1114;
  reg n1115;
  reg [15:0] n1116;
  reg [2:0] n1117;
  wire [15:0] n1118;
  reg [15:0] n1119;
  reg n1120;
  reg n1121;
  assign miso = n976; //(module output)
  assign bus_addr = addr; //(module output)
  assign bus_wdat = n1108; //(module output)
  assign bus_we = we; //(module output)
  assign bus_re = re; //(module output)
  /*# host_spi.vhdl:27:12 */
  assign sck_s = n1109; // (signal)
  /*# host_spi.vhdl:27:19 */
  assign mosi_s = n1110; // (signal)
  /*# host_spi.vhdl:27:27 */
  assign cs_s = n1111; // (signal)
  /*# host_spi.vhdl:28:12 */
  assign bits = n1112; // (signal)
  /*# host_spi.vhdl:29:12 */
  assign sh_in = n1113; // (signal)
  /*# host_spi.vhdl:30:12 */
  assign sh_out = n1114; // (signal)
  /*# host_spi.vhdl:31:12 */
  assign rd = n1115; // (signal)
  /*# host_spi.vhdl:32:12 */
  assign addr = n1116; // (signal)
  /*# host_spi.vhdl:33:12 */
  assign fetch = n1117; // (signal)
  /*# host_spi.vhdl:34:12 */
  assign word = n1119; // (signal)
  /*# host_spi.vhdl:35:12 */
  assign we = n1120; // (signal)
  /*# host_spi.vhdl:35:16 */
  assign re = n1121; // (signal)
  /*# host_spi.vhdl:40:23 */
  assign n976 = sh_out[15]; // extract
  /*# host_spi.vhdl:47:28 */
  assign n983 = sck_s[1:0]; // extract
  /*# host_spi.vhdl:47:41 */
  assign n984 = {n983, sck};
  /*# host_spi.vhdl:48:29 */
  assign n985 = mosi_s[1:0]; // extract
  /*# host_spi.vhdl:48:42 */
  assign n986 = {n985, mosi};
  /*# host_spi.vhdl:49:27 */
  assign n987 = cs_s[1:0]; // extract
  /*# host_spi.vhdl:49:40 */
  assign n988 = {n987, cs_n};
  /*# host_spi.vhdl:52:28 */
  assign n989 = fetch[1:0]; // extract
  /*# host_spi.vhdl:52:41 */
  assign n990 = {n989, re};
  /*# host_spi.vhdl:54:21 */
  assign n991 = fetch[1]; // extract
  /*# host_spi.vhdl:59:30 */
  assign n994 = addr + 16'b0000000000000001;
  /*# host_spi.vhdl:58:13 */
  assign n995 = we ? n994 : addr;
  /*# host_spi.vhdl:62:26 */
  assign n996 = sck_s[2]; // extract
  /*# host_spi.vhdl:62:30 */
  assign n997 = ~n996;
  /*# host_spi.vhdl:62:45 */
  assign n998 = sck_s[1]; // extract
  /*# host_spi.vhdl:62:36 */
  assign n999 = n998 & n997;
  /*# host_spi.vhdl:63:26 */
  assign n1000 = sck_s[2]; // extract
  /*# host_spi.vhdl:63:45 */
  assign n1001 = sck_s[1]; // extract
  /*# host_spi.vhdl:63:49 */
  assign n1002 = ~n1001;
  /*# host_spi.vhdl:63:36 */
  assign n1003 = n1002 & n1000;
  /*# host_spi.vhdl:65:22 */
  assign n1004 = ~rst_n;
  /*# host_spi.vhdl:65:35 */
  assign n1005 = cs_s[1]; // extract
  /*# host_spi.vhdl:65:28 */
  assign n1006 = n1004 | n1005;
  /*# host_spi.vhdl:70:31 */
  assign n1007 = sh_in[14:0]; // extract
  /*# host_spi.vhdl:70:53 */
  assign n1008 = mosi_s[1]; // extract
  /*# host_spi.vhdl:70:45 */
  assign n1009 = {n1007, n1008};
  /*# host_spi.vhdl:72:31 */
  assign n1011 = bits + 6'b000001;
  /*# host_spi.vhdl:73:22 */
  assign n1012 = {25'b0, bits};  // uext
  /*# host_spi.vhdl:75:34 */
  assign n1013 = n1009[7]; // extract
  /*# host_spi.vhdl:74:21 */
  assign n1015 = n1012 == 31'b0000000000000000000000000000111;
  /*# host_spi.vhdl:77:58 */
  assign n1016 = n1009[7:0]; // extract
  /*# host_spi.vhdl:76:21 */
  assign n1018 = n1012 == 31'b0000000000000000000000000001111;
  /*# host_spi.vhdl:79:57 */
  assign n1019 = n1009[7:0]; // extract
  /*# host_spi.vhdl:78:21 */
  assign n1021 = n1012 == 31'b0000000000000000000000000010111;
  /*# host_spi.vhdl:82:31 */
  assign n1022 = ~rd;
  /*# host_spi.vhdl:82:25 */
  assign n1023 = n1022 ? n1009 : n1108;
  /*# host_spi.vhdl:82:25 */
  assign n1025 = n1022 ? 6'b011000 : n1011;
  /*# host_spi.vhdl:82:25 */
  assign n1028 = n1022 ? 1'b1 : 1'b0;
  /*# host_spi.vhdl:81:21 */
  assign n1030 = n1012 == 31'b0000000000000000000000000100111;
  /*# host_spi.vhdl:87:21 */
  assign n1032 = n1012 == 31'b0000000000000000000000000101111;
  /*# host_spi.vhdl:73:17 */
  assign n1033 = {n1032, n1030, n1021, n1018, n1015};
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1033)
      5'b10000: n1034 = n1108;
      5'b01000: n1034 = n1023;
      5'b00100: n1034 = n1108;
      5'b00010: n1034 = n1108;
      5'b00001: n1034 = n1108;
      default: n1034 = n1108;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1033)
      5'b10000: n1036 = 6'b100000;
      5'b01000: n1036 = n1025;
      5'b00100: n1036 = n1011;
      5'b00010: n1036 = n1011;
      5'b00001: n1036 = n1011;
      default: n1036 = n1011;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1033)
      5'b10000: n1037 = rd;
      5'b01000: n1037 = rd;
      5'b00100: n1037 = rd;
      5'b00010: n1037 = rd;
      5'b00001: n1037 = n1013;
      default: n1037 = rd;
    endcase
  /*# host_spi.vhdl:32:12 */
  assign n1038 = n995[7:0]; // extract
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1033)
      5'b10000: n1039 = n1038;
      5'b01000: n1039 = n1038;
      5'b00100: n1039 = n1019;
      5'b00010: n1039 = n1038;
      5'b00001: n1039 = n1038;
      default: n1039 = n1038;
    endcase
  /*# host_spi.vhdl:32:12 */
  assign n1040 = n995[15:8]; // extract
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1033)
      5'b10000: n1041 = n1040;
      5'b01000: n1041 = n1040;
      5'b00100: n1041 = n1040;
      5'b00010: n1041 = n1016;
      5'b00001: n1041 = n1040;
      default: n1041 = n1040;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1033)
      5'b10000: n1043 = 1'b0;
      5'b01000: n1043 = n1028;
      5'b00100: n1043 = 1'b0;
      5'b00010: n1043 = 1'b0;
      5'b00001: n1043 = 1'b0;
      default: n1043 = 1'b0;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1033)
      5'b10000: n1045 = 1'b0;
      5'b01000: n1045 = 1'b0;
      5'b00100: n1045 = rd;
      5'b00010: n1045 = 1'b0;
      5'b00001: n1045 = 1'b0;
      default: n1045 = 1'b0;
    endcase
  /*# host_spi.vhdl:93:38 */
  assign n1046 = {25'b0, bits};  // uext
  /*# host_spi.vhdl:93:38 */
  assign n1048 = n1046 == 31'b0000000000000000000000000100000;
  /*# host_spi.vhdl:93:29 */
  assign n1049 = n1048 & rd;
  /*# host_spi.vhdl:96:36 */
  assign n1051 = addr + 16'b0000000000000001;
  /*# host_spi.vhdl:99:37 */
  assign n1052 = sh_out[14:0]; // extract
  /*# host_spi.vhdl:99:51 */
  assign n1054 = {n1052, 1'b0};
  /*# host_spi.vhdl:93:17 */
  assign n1055 = n1049 ? word : n1054;
  /*# host_spi.vhdl:92:13 */
  assign n1056 = n1061 ? n1051 : n995;
  /*# host_spi.vhdl:93:17 */
  assign n1059 = n1049 ? 1'b1 : 1'b0;
  /*# host_spi.vhdl:92:13 */
  assign n1060 = n1003 ? n1055 : sh_out;
  /*# host_spi.vhdl:92:13 */
  assign n1061 = n1049 & n1003;
  /*# host_spi.vhdl:92:13 */
  assign n1063 = n1003 ? n1059 : 1'b0;
  /*# host_spi.vhdl:69:13 */
  assign n1064 = n999 ? n1034 : n1108;
  /*# host_spi.vhdl:69:13 */
  assign n1065 = n999 ? n1036 : bits;
  /*# host_spi.vhdl:69:13 */
  assign n1066 = n999 ? n1009 : sh_in;
  /*# host_spi.vhdl:69:13 */
  assign n1067 = n999 ? sh_out : n1060;
  /*# host_spi.vhdl:69:13 */
  assign n1068 = n999 ? n1037 : rd;
  /*# host_spi.vhdl:69:13 */
  assign n1069 = {n1041, n1039};
  /*# host_spi.vhdl:69:13 */
  assign n1070 = n999 ? n1069 : n1056;
  /*# host_spi.vhdl:69:13 */
  assign n1072 = n999 ? n1043 : 1'b0;
  /*# host_spi.vhdl:69:13 */
  assign n1073 = n999 ? n1045 : n1063;
  /*# host_spi.vhdl:65:13 */
  assign n1075 = n1006 ? n1108 : n1064;
  /*# host_spi.vhdl:65:13 */
  assign n1077 = n1006 ? 6'b000000 : n1065;
  /*# host_spi.vhdl:65:13 */
  assign n1078 = n1006 ? sh_in : n1066;
  /*# host_spi.vhdl:65:13 */
  assign n1080 = n1006 ? 16'b0000000000000000 : n1067;
  /*# host_spi.vhdl:65:13 */
  assign n1082 = n1006 ? 1'b0 : n1068;
  /*# host_spi.vhdl:65:13 */
  assign n1083 = n1006 ? n995 : n1070;
  /*# host_spi.vhdl:65:13 */
  assign n1085 = n1006 ? 1'b0 : n1072;
  /*# host_spi.vhdl:65:13 */
  assign n1088 = n1006 ? 1'b0 : n1073;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1108 <= n1075;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1109 <= n984;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1110 <= n986;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1111 <= n988;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1112 <= n1077;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1113 <= n1078;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1114 <= n1080;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1115 <= n1082;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1116 <= n1083;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1117 <= n990;
  /*# host_spi.vhdl:46:9 */
  assign n1118 = n991 ? bus_rdat : word;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1119 <= n1118;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1120 <= n1085;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1121 <= n1088;
endmodule

module tt_um_kfilipekk_pemu
  (input  [7:0] ui_in,
   output [7:0] uo_out,
   input  [7:0] uio_in,
   output [7:0] uio_out,
   output [7:0] uio_oe,
   input  ena,
   input  clk,
   input  rst_n);
  wire [15:0] addr;
  wire [15:0] wdat;
  wire [15:0] rdat;
  wire we;
  wire re;
  wire miso;
  wire prog_sel;
  wire from_prog;
  wire [1:0] bank;
  wire [23:0] praddr;
  wire [63:0] prdata;
  wire [15:0] reg_dat;
  wire [15:0] scratch;
  wire [191:0] snap;
  wire [15:0] code;
  wire [15:0] hits;
  wire armed;
  wire ev;
  wire [39:0] grp;
  wire n3;
  wire n4;
  wire n5;
  wire [7:0] n12;
  wire n14;
  wire n15;
  wire [5:0] n17;
  wire [5:0] n18;
  wire [5:0] n19;
  wire [5:0] n20;
  wire [23:0] n21;
  wire n22;
  wire [7:0] n23;
  wire n25;
  wire n30;
  wire n32;
  wire n33;
  wire [15:0] n34;
  wire n36;
  wire n44;
  wire [4:0] n47;
  wire n49;
  wire [4:0] n51;
  wire [4:0] n52;
  wire n53;
  wire [4:0] n55;
  wire [4:0] n56;
  wire n57;
  wire [4:0] n59;
  wire [4:0] n60;
  wire n61;
  wire [4:0] n63;
  wire [4:0] n64;
  wire n65;
  wire [4:0] n67;
  wire [4:0] n68;
  wire n69;
  wire [4:0] n71;
  wire [4:0] n72;
  wire n73;
  wire [4:0] n75;
  wire [4:0] n76;
  wire n77;
  wire [4:0] n79;
  wire [4:0] n80;
  wire n81;
  wire [4:0] n83;
  wire [4:0] n84;
  wire n85;
  wire [4:0] n87;
  wire [4:0] n88;
  wire n89;
  wire [4:0] n91;
  wire [4:0] n92;
  wire n93;
  wire [4:0] n95;
  wire [4:0] n96;
  wire n97;
  wire [4:0] n99;
  wire [4:0] n100;
  wire n101;
  wire [4:0] n103;
  wire [4:0] n104;
  wire n105;
  wire [4:0] n107;
  wire [4:0] n108;
  wire n109;
  wire [4:0] n111;
  wire [4:0] n112;
  wire n113;
  wire [4:0] n115;
  wire [4:0] n116;
  wire n117;
  wire [4:0] n119;
  wire [4:0] n120;
  wire n121;
  wire [4:0] n123;
  wire [4:0] n124;
  wire n125;
  wire [4:0] n127;
  wire [4:0] n128;
  wire n129;
  wire [4:0] n131;
  wire [4:0] n132;
  wire n133;
  wire [4:0] n135;
  wire [4:0] n136;
  wire n137;
  wire [4:0] n139;
  wire [4:0] n140;
  wire n148;
  wire [4:0] n151;
  wire n153;
  wire [4:0] n155;
  wire [4:0] n156;
  wire n157;
  wire [4:0] n159;
  wire [4:0] n160;
  wire n161;
  wire [4:0] n163;
  wire [4:0] n164;
  wire n165;
  wire [4:0] n167;
  wire [4:0] n168;
  wire n169;
  wire [4:0] n171;
  wire [4:0] n172;
  wire n173;
  wire [4:0] n175;
  wire [4:0] n176;
  wire n177;
  wire [4:0] n179;
  wire [4:0] n180;
  wire n181;
  wire [4:0] n183;
  wire [4:0] n184;
  wire n185;
  wire [4:0] n187;
  wire [4:0] n188;
  wire n189;
  wire [4:0] n191;
  wire [4:0] n192;
  wire n193;
  wire [4:0] n195;
  wire [4:0] n196;
  wire n197;
  wire [4:0] n199;
  wire [4:0] n200;
  wire n201;
  wire [4:0] n203;
  wire [4:0] n204;
  wire n205;
  wire [4:0] n207;
  wire [4:0] n208;
  wire n209;
  wire [4:0] n211;
  wire [4:0] n212;
  wire n213;
  wire [4:0] n215;
  wire [4:0] n216;
  wire n217;
  wire [4:0] n219;
  wire [4:0] n220;
  wire n221;
  wire [4:0] n223;
  wire [4:0] n224;
  wire n225;
  wire [4:0] n227;
  wire [4:0] n228;
  wire n229;
  wire [4:0] n231;
  wire [4:0] n232;
  wire n233;
  wire [4:0] n235;
  wire [4:0] n236;
  wire n237;
  wire [4:0] n239;
  wire [4:0] n240;
  wire n241;
  wire [4:0] n243;
  wire [4:0] n244;
  wire n252;
  wire [4:0] n255;
  wire n257;
  wire [4:0] n259;
  wire [4:0] n260;
  wire n261;
  wire [4:0] n263;
  wire [4:0] n264;
  wire n265;
  wire [4:0] n267;
  wire [4:0] n268;
  wire n269;
  wire [4:0] n271;
  wire [4:0] n272;
  wire n273;
  wire [4:0] n275;
  wire [4:0] n276;
  wire n277;
  wire [4:0] n279;
  wire [4:0] n280;
  wire n281;
  wire [4:0] n283;
  wire [4:0] n284;
  wire n285;
  wire [4:0] n287;
  wire [4:0] n288;
  wire n289;
  wire [4:0] n291;
  wire [4:0] n292;
  wire n293;
  wire [4:0] n295;
  wire [4:0] n296;
  wire n297;
  wire [4:0] n299;
  wire [4:0] n300;
  wire n301;
  wire [4:0] n303;
  wire [4:0] n304;
  wire n305;
  wire [4:0] n307;
  wire [4:0] n308;
  wire n309;
  wire [4:0] n311;
  wire [4:0] n312;
  wire n313;
  wire [4:0] n315;
  wire [4:0] n316;
  wire n317;
  wire [4:0] n319;
  wire [4:0] n320;
  wire n321;
  wire [4:0] n323;
  wire [4:0] n324;
  wire n325;
  wire [4:0] n327;
  wire [4:0] n328;
  wire n329;
  wire [4:0] n331;
  wire [4:0] n332;
  wire n333;
  wire [4:0] n335;
  wire [4:0] n336;
  wire n337;
  wire [4:0] n339;
  wire [4:0] n340;
  wire n341;
  wire [4:0] n343;
  wire [4:0] n344;
  wire n345;
  wire [4:0] n347;
  wire [4:0] n348;
  wire n356;
  wire [4:0] n359;
  wire n361;
  wire [4:0] n363;
  wire [4:0] n364;
  wire n365;
  wire [4:0] n367;
  wire [4:0] n368;
  wire n369;
  wire [4:0] n371;
  wire [4:0] n372;
  wire n373;
  wire [4:0] n375;
  wire [4:0] n376;
  wire n377;
  wire [4:0] n379;
  wire [4:0] n380;
  wire n381;
  wire [4:0] n383;
  wire [4:0] n384;
  wire n385;
  wire [4:0] n387;
  wire [4:0] n388;
  wire n389;
  wire [4:0] n391;
  wire [4:0] n392;
  wire n393;
  wire [4:0] n395;
  wire [4:0] n396;
  wire n397;
  wire [4:0] n399;
  wire [4:0] n400;
  wire n401;
  wire [4:0] n403;
  wire [4:0] n404;
  wire n405;
  wire [4:0] n407;
  wire [4:0] n408;
  wire n409;
  wire [4:0] n411;
  wire [4:0] n412;
  wire n413;
  wire [4:0] n415;
  wire [4:0] n416;
  wire n417;
  wire [4:0] n419;
  wire [4:0] n420;
  wire n421;
  wire [4:0] n423;
  wire [4:0] n424;
  wire n425;
  wire [4:0] n427;
  wire [4:0] n428;
  wire n429;
  wire [4:0] n431;
  wire [4:0] n432;
  wire n433;
  wire [4:0] n435;
  wire [4:0] n436;
  wire n437;
  wire [4:0] n439;
  wire [4:0] n440;
  wire n441;
  wire [4:0] n443;
  wire [4:0] n444;
  wire n445;
  wire [4:0] n447;
  wire [4:0] n448;
  wire n449;
  wire [4:0] n451;
  wire [4:0] n452;
  wire n460;
  wire [4:0] n463;
  wire n465;
  wire [4:0] n467;
  wire [4:0] n468;
  wire n469;
  wire [4:0] n471;
  wire [4:0] n472;
  wire n473;
  wire [4:0] n475;
  wire [4:0] n476;
  wire n477;
  wire [4:0] n479;
  wire [4:0] n480;
  wire n481;
  wire [4:0] n483;
  wire [4:0] n484;
  wire n485;
  wire [4:0] n487;
  wire [4:0] n488;
  wire n489;
  wire [4:0] n491;
  wire [4:0] n492;
  wire n493;
  wire [4:0] n495;
  wire [4:0] n496;
  wire n497;
  wire [4:0] n499;
  wire [4:0] n500;
  wire n501;
  wire [4:0] n503;
  wire [4:0] n504;
  wire n505;
  wire [4:0] n507;
  wire [4:0] n508;
  wire n509;
  wire [4:0] n511;
  wire [4:0] n512;
  wire n513;
  wire [4:0] n515;
  wire [4:0] n516;
  wire n517;
  wire [4:0] n519;
  wire [4:0] n520;
  wire n521;
  wire [4:0] n523;
  wire [4:0] n524;
  wire n525;
  wire [4:0] n527;
  wire [4:0] n528;
  wire n529;
  wire [4:0] n531;
  wire [4:0] n532;
  wire n533;
  wire [4:0] n535;
  wire [4:0] n536;
  wire n537;
  wire [4:0] n539;
  wire [4:0] n540;
  wire n541;
  wire [4:0] n543;
  wire [4:0] n544;
  wire n545;
  wire [4:0] n547;
  wire [4:0] n548;
  wire n549;
  wire [4:0] n551;
  wire [4:0] n552;
  wire n553;
  wire [4:0] n555;
  wire [4:0] n556;
  wire n564;
  wire [4:0] n567;
  wire n569;
  wire [4:0] n571;
  wire [4:0] n572;
  wire n573;
  wire [4:0] n575;
  wire [4:0] n576;
  wire n577;
  wire [4:0] n579;
  wire [4:0] n580;
  wire n581;
  wire [4:0] n583;
  wire [4:0] n584;
  wire n585;
  wire [4:0] n587;
  wire [4:0] n588;
  wire n589;
  wire [4:0] n591;
  wire [4:0] n592;
  wire n593;
  wire [4:0] n595;
  wire [4:0] n596;
  wire n597;
  wire [4:0] n599;
  wire [4:0] n600;
  wire n601;
  wire [4:0] n603;
  wire [4:0] n604;
  wire n605;
  wire [4:0] n607;
  wire [4:0] n608;
  wire n609;
  wire [4:0] n611;
  wire [4:0] n612;
  wire n613;
  wire [4:0] n615;
  wire [4:0] n616;
  wire n617;
  wire [4:0] n619;
  wire [4:0] n620;
  wire n621;
  wire [4:0] n623;
  wire [4:0] n624;
  wire n625;
  wire [4:0] n627;
  wire [4:0] n628;
  wire n629;
  wire [4:0] n631;
  wire [4:0] n632;
  wire n633;
  wire [4:0] n635;
  wire [4:0] n636;
  wire n637;
  wire [4:0] n639;
  wire [4:0] n640;
  wire n641;
  wire [4:0] n643;
  wire [4:0] n644;
  wire n645;
  wire [4:0] n647;
  wire [4:0] n648;
  wire n649;
  wire [4:0] n651;
  wire [4:0] n652;
  wire n653;
  wire [4:0] n655;
  wire [4:0] n656;
  wire n657;
  wire [4:0] n659;
  wire [4:0] n660;
  wire n668;
  wire [4:0] n671;
  wire n673;
  wire [4:0] n675;
  wire [4:0] n676;
  wire n677;
  wire [4:0] n679;
  wire [4:0] n680;
  wire n681;
  wire [4:0] n683;
  wire [4:0] n684;
  wire n685;
  wire [4:0] n687;
  wire [4:0] n688;
  wire n689;
  wire [4:0] n691;
  wire [4:0] n692;
  wire n693;
  wire [4:0] n695;
  wire [4:0] n696;
  wire n697;
  wire [4:0] n699;
  wire [4:0] n700;
  wire n701;
  wire [4:0] n703;
  wire [4:0] n704;
  wire n705;
  wire [4:0] n707;
  wire [4:0] n708;
  wire n709;
  wire [4:0] n711;
  wire [4:0] n712;
  wire n713;
  wire [4:0] n715;
  wire [4:0] n716;
  wire n717;
  wire [4:0] n719;
  wire [4:0] n720;
  wire n721;
  wire [4:0] n723;
  wire [4:0] n724;
  wire n725;
  wire [4:0] n727;
  wire [4:0] n728;
  wire n729;
  wire [4:0] n731;
  wire [4:0] n732;
  wire n733;
  wire [4:0] n735;
  wire [4:0] n736;
  wire n737;
  wire [4:0] n739;
  wire [4:0] n740;
  wire n741;
  wire [4:0] n743;
  wire [4:0] n744;
  wire n745;
  wire [4:0] n747;
  wire [4:0] n748;
  wire n749;
  wire [4:0] n751;
  wire [4:0] n752;
  wire n753;
  wire [4:0] n755;
  wire [4:0] n756;
  wire n757;
  wire [4:0] n759;
  wire [4:0] n760;
  wire n761;
  wire [4:0] n763;
  wire [4:0] n764;
  wire n772;
  wire [4:0] n775;
  wire n777;
  wire [4:0] n779;
  wire [4:0] n780;
  wire n781;
  wire [4:0] n783;
  wire [4:0] n784;
  wire n785;
  wire [4:0] n787;
  wire [4:0] n788;
  wire n789;
  wire [4:0] n791;
  wire [4:0] n792;
  wire n793;
  wire [4:0] n795;
  wire [4:0] n796;
  wire n797;
  wire [4:0] n799;
  wire [4:0] n800;
  wire n801;
  wire [4:0] n803;
  wire [4:0] n804;
  wire n805;
  wire [4:0] n807;
  wire [4:0] n808;
  wire n809;
  wire [4:0] n811;
  wire [4:0] n812;
  wire n813;
  wire [4:0] n815;
  wire [4:0] n816;
  wire n817;
  wire [4:0] n819;
  wire [4:0] n820;
  wire n821;
  wire [4:0] n823;
  wire [4:0] n824;
  wire n825;
  wire [4:0] n827;
  wire [4:0] n828;
  wire n829;
  wire [4:0] n831;
  wire [4:0] n832;
  wire n833;
  wire [4:0] n835;
  wire [4:0] n836;
  wire n837;
  wire [4:0] n839;
  wire [4:0] n840;
  wire n841;
  wire [4:0] n843;
  wire [4:0] n844;
  wire n845;
  wire [4:0] n847;
  wire [4:0] n848;
  wire n849;
  wire [4:0] n851;
  wire [4:0] n852;
  wire n853;
  wire [4:0] n855;
  wire [4:0] n856;
  wire n857;
  wire [4:0] n859;
  wire [4:0] n860;
  wire n861;
  wire [4:0] n863;
  wire [4:0] n864;
  wire n865;
  wire [4:0] n867;
  wire [4:0] n868;
  wire n870;
  wire n873;
  wire [39:0] n874;
  wire [39:0] n875;
  wire n877;
  wire n879;
  wire [39:0] n881;
  wire [4:0] n882;
  wire [15:0] n883;
  wire [4:0] n884;
  wire [15:0] n885;
  wire [15:0] n886;
  wire [4:0] n887;
  wire [15:0] n888;
  wire [15:0] n889;
  wire [4:0] n890;
  wire [15:0] n891;
  wire [15:0] n892;
  wire [4:0] n893;
  wire [15:0] n894;
  wire [15:0] n895;
  wire [4:0] n896;
  wire [15:0] n897;
  wire [15:0] n898;
  wire [4:0] n899;
  wire [15:0] n900;
  wire [15:0] n901;
  wire [4:0] n902;
  wire [15:0] n903;
  wire [15:0] n904;
  wire [15:0] n906;
  wire [15:0] n907;
  wire [15:0] n908;
  wire [1:0] n909;
  wire [30:0] n911;
  wire n913;
  wire n915;
  wire n917;
  wire n919;
  wire [3:0] n920;
  reg [15:0] n923;
  wire n924;
  wire [1:0] n925;
  wire [15:0] n926;
  wire n928;
  wire [1:0] n929;
  wire [15:0] n930;
  wire [15:0] n932;
  wire [15:0] n934;
  wire [15:0] n936;
  wire n938;
  wire n940;
  wire [39:0] n941;
  wire [1:0] n953;
  wire [15:0] n956;
  wire [7:0] n958;
  localparam [7:0] n959 = 8'b00000000;
  localparam [7:0] n960 = 8'b00000000;
  reg n961;
  reg [1:0] n962;
  reg [15:0] n963;
  reg [15:0] n964;
  reg [15:0] n965;
  reg [15:0] n966;
  reg n967;
  reg n968;
  reg [39:0] n969;
  wire [15:0] n970;
  assign uo_out = n958; //(module output)
  assign uio_out = n959; //(module output)
  assign uio_oe = n960; //(module output)
  /*# pemu_top.vhdl:36:18 */
  assign rdat = n956; // (signal)
  /*# pemu_top.vhdl:39:12 */
  assign prog_sel = n15; // (signal)
  /*# pemu_top.vhdl:40:12 */
  assign from_prog = n961; // (signal)
  /*# pemu_top.vhdl:41:12 */
  assign bank = n962; // (signal)
  /*# pemu_top.vhdl:42:12 */
  assign praddr = n21; // (signal)
  /*# pemu_top.vhdl:44:12 */
  assign reg_dat = n963; // (signal)
  /*# pemu_top.vhdl:45:12 */
  assign scratch = n964; // (signal)
  /*# pemu_top.vhdl:47:12 */
  assign code = n965; // (signal)
  /*# pemu_top.vhdl:47:18 */
  assign hits = n966; // (signal)
  /*# pemu_top.vhdl:48:12 */
  assign armed = n967; // (signal)
  /*# pemu_top.vhdl:48:19 */
  assign ev = n968; // (signal)
  /*# pemu_top.vhdl:50:12 */
  assign grp = n969; // (signal)
  /*# pemu_top.vhdl:63:5 */
  host_spi_Brtl u_host (
    .clk(clk),
    .rst_n(rst_n),
    .sck(n3),
    .mosi(n4),
    .cs_n(n5),
    .bus_rdat(rdat),
    .miso(miso),
    .bus_addr(addr),
    .bus_wdat(wdat),
    .bus_we(we),
    .bus_re(re));
  /*# pemu_top.vhdl:66:25 */
  assign n3 = ui_in[0]; // extract
  /*# pemu_top.vhdl:66:43 */
  assign n4 = ui_in[1]; // extract
  /*# pemu_top.vhdl:66:61 */
  assign n5 = ui_in[2]; // extract
  /*# pemu_top.vhdl:71:30 */
  assign n12 = addr[15:8]; // extract
  /*# pemu_top.vhdl:71:44 */
  assign n14 = n12 == 8'b00000000;
  /*# pemu_top.vhdl:71:21 */
  assign n15 = n14 ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:74:30 */
  assign n17 = addr[5:0]; // extract
  /*# pemu_top.vhdl:74:30 */
  assign n18 = addr[5:0]; // extract
  /*# pemu_top.vhdl:74:30 */
  assign n19 = addr[5:0]; // extract
  /*# pemu_top.vhdl:74:30 */
  assign n20 = addr[5:0]; // extract
  /*# pemu_top.vhdl:74:15 */
  assign n21 = {n17, n18, n19, n20};
  /*# pemu_top.vhdl:76:5 */
  prog_mem_Brtl u_prog (
    .clk(clk),
    .we(n22),
    .waddr(n23),
    .wdata(wdat),
    .raddr(praddr),
    .rdata(prdata));
  /*# pemu_top.vhdl:78:34 */
  assign n22 = we & prog_sel;
  /*# pemu_top.vhdl:78:61 */
  assign n23 = addr[7:0]; // extract
  /*# pemu_top.vhdl:82:5 */
  tdc_line #(
    .N(192))
    u_tdc (
    .clk(clk),
    .din(n25),
    .snap(snap));
  /*# pemu_top.vhdl:84:43 */
  assign n25 = ui_in[3]; // extract
  /*# pemu_top.vhdl:89:22 */
  assign n30 = ~rst_n;
  /*# pemu_top.vhdl:97:38 */
  assign n32 = addr == 16'b1000000000000001;
  /*# pemu_top.vhdl:97:29 */
  assign n33 = n32 & we;
  /*# pemu_top.vhdl:97:17 */
  assign n34 = n33 ? wdat : scratch;
  /*# pemu_top.vhdl:103:35 */
  assign n36 = snap == 192'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
  /*# pemu_top.vhdl:56:17 */
  assign n44 = snap[23]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n47 = n44 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n49 = snap[22]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n51 = n47 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n52 = n49 ? n51 : n47;
  /*# pemu_top.vhdl:56:17 */
  assign n53 = snap[21]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n55 = n52 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n56 = n53 ? n55 : n52;
  /*# pemu_top.vhdl:56:17 */
  assign n57 = snap[20]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n59 = n56 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n60 = n57 ? n59 : n56;
  /*# pemu_top.vhdl:56:17 */
  assign n61 = snap[19]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n63 = n60 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n64 = n61 ? n63 : n60;
  /*# pemu_top.vhdl:56:17 */
  assign n65 = snap[18]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n67 = n64 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n68 = n65 ? n67 : n64;
  /*# pemu_top.vhdl:56:17 */
  assign n69 = snap[17]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n71 = n68 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n72 = n69 ? n71 : n68;
  /*# pemu_top.vhdl:56:17 */
  assign n73 = snap[16]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n75 = n72 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n76 = n73 ? n75 : n72;
  /*# pemu_top.vhdl:56:17 */
  assign n77 = snap[15]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n79 = n76 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n80 = n77 ? n79 : n76;
  /*# pemu_top.vhdl:56:17 */
  assign n81 = snap[14]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n83 = n80 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n84 = n81 ? n83 : n80;
  /*# pemu_top.vhdl:56:17 */
  assign n85 = snap[13]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n87 = n84 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n88 = n85 ? n87 : n84;
  /*# pemu_top.vhdl:56:17 */
  assign n89 = snap[12]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n91 = n88 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n92 = n89 ? n91 : n88;
  /*# pemu_top.vhdl:56:17 */
  assign n93 = snap[11]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n95 = n92 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n96 = n93 ? n95 : n92;
  /*# pemu_top.vhdl:56:17 */
  assign n97 = snap[10]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n99 = n96 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n100 = n97 ? n99 : n96;
  /*# pemu_top.vhdl:56:17 */
  assign n101 = snap[9]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n103 = n100 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n104 = n101 ? n103 : n100;
  /*# pemu_top.vhdl:56:17 */
  assign n105 = snap[8]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n107 = n104 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n108 = n105 ? n107 : n104;
  /*# pemu_top.vhdl:56:17 */
  assign n109 = snap[7]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n111 = n108 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n112 = n109 ? n111 : n108;
  /*# pemu_top.vhdl:56:17 */
  assign n113 = snap[6]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n115 = n112 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n116 = n113 ? n115 : n112;
  /*# pemu_top.vhdl:56:17 */
  assign n117 = snap[5]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n119 = n116 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n120 = n117 ? n119 : n116;
  /*# pemu_top.vhdl:56:17 */
  assign n121 = snap[4]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n123 = n120 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n124 = n121 ? n123 : n120;
  /*# pemu_top.vhdl:56:17 */
  assign n125 = snap[3]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n127 = n124 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n128 = n125 ? n127 : n124;
  /*# pemu_top.vhdl:56:17 */
  assign n129 = snap[2]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n131 = n128 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n132 = n129 ? n131 : n128;
  /*# pemu_top.vhdl:56:17 */
  assign n133 = snap[1]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n135 = n132 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n136 = n133 ? n135 : n132;
  /*# pemu_top.vhdl:56:17 */
  assign n137 = snap[0]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n139 = n136 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n140 = n137 ? n139 : n136;
  /*# pemu_top.vhdl:56:17 */
  assign n148 = snap[47]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n151 = n148 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n153 = snap[46]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n155 = n151 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n156 = n153 ? n155 : n151;
  /*# pemu_top.vhdl:56:17 */
  assign n157 = snap[45]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n159 = n156 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n160 = n157 ? n159 : n156;
  /*# pemu_top.vhdl:56:17 */
  assign n161 = snap[44]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n163 = n160 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n164 = n161 ? n163 : n160;
  /*# pemu_top.vhdl:56:17 */
  assign n165 = snap[43]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n167 = n164 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n168 = n165 ? n167 : n164;
  /*# pemu_top.vhdl:56:17 */
  assign n169 = snap[42]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n171 = n168 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n172 = n169 ? n171 : n168;
  /*# pemu_top.vhdl:56:17 */
  assign n173 = snap[41]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n175 = n172 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n176 = n173 ? n175 : n172;
  /*# pemu_top.vhdl:56:17 */
  assign n177 = snap[40]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n179 = n176 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n180 = n177 ? n179 : n176;
  /*# pemu_top.vhdl:56:17 */
  assign n181 = snap[39]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n183 = n180 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n184 = n181 ? n183 : n180;
  /*# pemu_top.vhdl:56:17 */
  assign n185 = snap[38]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n187 = n184 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n188 = n185 ? n187 : n184;
  /*# pemu_top.vhdl:56:17 */
  assign n189 = snap[37]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n191 = n188 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n192 = n189 ? n191 : n188;
  /*# pemu_top.vhdl:56:17 */
  assign n193 = snap[36]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n195 = n192 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n196 = n193 ? n195 : n192;
  /*# pemu_top.vhdl:56:17 */
  assign n197 = snap[35]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n199 = n196 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n200 = n197 ? n199 : n196;
  /*# pemu_top.vhdl:56:17 */
  assign n201 = snap[34]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n203 = n200 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n204 = n201 ? n203 : n200;
  /*# pemu_top.vhdl:56:17 */
  assign n205 = snap[33]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n207 = n204 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n208 = n205 ? n207 : n204;
  /*# pemu_top.vhdl:56:17 */
  assign n209 = snap[32]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n211 = n208 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n212 = n209 ? n211 : n208;
  /*# pemu_top.vhdl:56:17 */
  assign n213 = snap[31]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n215 = n212 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n216 = n213 ? n215 : n212;
  /*# pemu_top.vhdl:56:17 */
  assign n217 = snap[30]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n219 = n216 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n220 = n217 ? n219 : n216;
  /*# pemu_top.vhdl:56:17 */
  assign n221 = snap[29]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n223 = n220 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n224 = n221 ? n223 : n220;
  /*# pemu_top.vhdl:56:17 */
  assign n225 = snap[28]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n227 = n224 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n228 = n225 ? n227 : n224;
  /*# pemu_top.vhdl:56:17 */
  assign n229 = snap[27]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n231 = n228 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n232 = n229 ? n231 : n228;
  /*# pemu_top.vhdl:56:17 */
  assign n233 = snap[26]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n235 = n232 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n236 = n233 ? n235 : n232;
  /*# pemu_top.vhdl:56:17 */
  assign n237 = snap[25]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n239 = n236 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n240 = n237 ? n239 : n236;
  /*# pemu_top.vhdl:56:17 */
  assign n241 = snap[24]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n243 = n240 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n244 = n241 ? n243 : n240;
  /*# pemu_top.vhdl:56:17 */
  assign n252 = snap[71]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n255 = n252 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n257 = snap[70]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n259 = n255 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n260 = n257 ? n259 : n255;
  /*# pemu_top.vhdl:56:17 */
  assign n261 = snap[69]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n263 = n260 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n264 = n261 ? n263 : n260;
  /*# pemu_top.vhdl:56:17 */
  assign n265 = snap[68]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n267 = n264 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n268 = n265 ? n267 : n264;
  /*# pemu_top.vhdl:56:17 */
  assign n269 = snap[67]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n271 = n268 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n272 = n269 ? n271 : n268;
  /*# pemu_top.vhdl:56:17 */
  assign n273 = snap[66]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n275 = n272 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n276 = n273 ? n275 : n272;
  /*# pemu_top.vhdl:56:17 */
  assign n277 = snap[65]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n279 = n276 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n280 = n277 ? n279 : n276;
  /*# pemu_top.vhdl:56:17 */
  assign n281 = snap[64]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n283 = n280 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n284 = n281 ? n283 : n280;
  /*# pemu_top.vhdl:56:17 */
  assign n285 = snap[63]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n287 = n284 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n288 = n285 ? n287 : n284;
  /*# pemu_top.vhdl:56:17 */
  assign n289 = snap[62]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n291 = n288 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n292 = n289 ? n291 : n288;
  /*# pemu_top.vhdl:56:17 */
  assign n293 = snap[61]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n295 = n292 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n296 = n293 ? n295 : n292;
  /*# pemu_top.vhdl:56:17 */
  assign n297 = snap[60]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n299 = n296 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n300 = n297 ? n299 : n296;
  /*# pemu_top.vhdl:56:17 */
  assign n301 = snap[59]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n303 = n300 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n304 = n301 ? n303 : n300;
  /*# pemu_top.vhdl:56:17 */
  assign n305 = snap[58]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n307 = n304 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n308 = n305 ? n307 : n304;
  /*# pemu_top.vhdl:56:17 */
  assign n309 = snap[57]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n311 = n308 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n312 = n309 ? n311 : n308;
  /*# pemu_top.vhdl:56:17 */
  assign n313 = snap[56]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n315 = n312 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n316 = n313 ? n315 : n312;
  /*# pemu_top.vhdl:56:17 */
  assign n317 = snap[55]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n319 = n316 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n320 = n317 ? n319 : n316;
  /*# pemu_top.vhdl:56:17 */
  assign n321 = snap[54]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n323 = n320 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n324 = n321 ? n323 : n320;
  /*# pemu_top.vhdl:56:17 */
  assign n325 = snap[53]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n327 = n324 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n328 = n325 ? n327 : n324;
  /*# pemu_top.vhdl:56:17 */
  assign n329 = snap[52]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n331 = n328 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n332 = n329 ? n331 : n328;
  /*# pemu_top.vhdl:56:17 */
  assign n333 = snap[51]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n335 = n332 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n336 = n333 ? n335 : n332;
  /*# pemu_top.vhdl:56:17 */
  assign n337 = snap[50]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n339 = n336 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n340 = n337 ? n339 : n336;
  /*# pemu_top.vhdl:56:17 */
  assign n341 = snap[49]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n343 = n340 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n344 = n341 ? n343 : n340;
  /*# pemu_top.vhdl:56:17 */
  assign n345 = snap[48]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n347 = n344 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n348 = n345 ? n347 : n344;
  /*# pemu_top.vhdl:56:17 */
  assign n356 = snap[95]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n359 = n356 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n361 = snap[94]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n363 = n359 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n364 = n361 ? n363 : n359;
  /*# pemu_top.vhdl:56:17 */
  assign n365 = snap[93]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n367 = n364 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n368 = n365 ? n367 : n364;
  /*# pemu_top.vhdl:56:17 */
  assign n369 = snap[92]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n371 = n368 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n372 = n369 ? n371 : n368;
  /*# pemu_top.vhdl:56:17 */
  assign n373 = snap[91]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n375 = n372 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n376 = n373 ? n375 : n372;
  /*# pemu_top.vhdl:56:17 */
  assign n377 = snap[90]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n379 = n376 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n380 = n377 ? n379 : n376;
  /*# pemu_top.vhdl:56:17 */
  assign n381 = snap[89]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n383 = n380 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n384 = n381 ? n383 : n380;
  /*# pemu_top.vhdl:56:17 */
  assign n385 = snap[88]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n387 = n384 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n388 = n385 ? n387 : n384;
  /*# pemu_top.vhdl:56:17 */
  assign n389 = snap[87]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n391 = n388 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n392 = n389 ? n391 : n388;
  /*# pemu_top.vhdl:56:17 */
  assign n393 = snap[86]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n395 = n392 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n396 = n393 ? n395 : n392;
  /*# pemu_top.vhdl:56:17 */
  assign n397 = snap[85]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n399 = n396 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n400 = n397 ? n399 : n396;
  /*# pemu_top.vhdl:56:17 */
  assign n401 = snap[84]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n403 = n400 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n404 = n401 ? n403 : n400;
  /*# pemu_top.vhdl:56:17 */
  assign n405 = snap[83]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n407 = n404 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n408 = n405 ? n407 : n404;
  /*# pemu_top.vhdl:56:17 */
  assign n409 = snap[82]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n411 = n408 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n412 = n409 ? n411 : n408;
  /*# pemu_top.vhdl:56:17 */
  assign n413 = snap[81]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n415 = n412 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n416 = n413 ? n415 : n412;
  /*# pemu_top.vhdl:56:17 */
  assign n417 = snap[80]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n419 = n416 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n420 = n417 ? n419 : n416;
  /*# pemu_top.vhdl:56:17 */
  assign n421 = snap[79]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n423 = n420 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n424 = n421 ? n423 : n420;
  /*# pemu_top.vhdl:56:17 */
  assign n425 = snap[78]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n427 = n424 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n428 = n425 ? n427 : n424;
  /*# pemu_top.vhdl:56:17 */
  assign n429 = snap[77]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n431 = n428 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n432 = n429 ? n431 : n428;
  /*# pemu_top.vhdl:56:17 */
  assign n433 = snap[76]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n435 = n432 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n436 = n433 ? n435 : n432;
  /*# pemu_top.vhdl:56:17 */
  assign n437 = snap[75]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n439 = n436 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n440 = n437 ? n439 : n436;
  /*# pemu_top.vhdl:56:17 */
  assign n441 = snap[74]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n443 = n440 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n444 = n441 ? n443 : n440;
  /*# pemu_top.vhdl:56:17 */
  assign n445 = snap[73]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n447 = n444 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n448 = n445 ? n447 : n444;
  /*# pemu_top.vhdl:56:17 */
  assign n449 = snap[72]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n451 = n448 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n452 = n449 ? n451 : n448;
  /*# pemu_top.vhdl:56:17 */
  assign n460 = snap[119]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n463 = n460 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n465 = snap[118]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n467 = n463 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n468 = n465 ? n467 : n463;
  /*# pemu_top.vhdl:56:17 */
  assign n469 = snap[117]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n471 = n468 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n472 = n469 ? n471 : n468;
  /*# pemu_top.vhdl:56:17 */
  assign n473 = snap[116]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n475 = n472 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n476 = n473 ? n475 : n472;
  /*# pemu_top.vhdl:56:17 */
  assign n477 = snap[115]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n479 = n476 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n480 = n477 ? n479 : n476;
  /*# pemu_top.vhdl:56:17 */
  assign n481 = snap[114]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n483 = n480 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n484 = n481 ? n483 : n480;
  /*# pemu_top.vhdl:56:17 */
  assign n485 = snap[113]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n487 = n484 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n488 = n485 ? n487 : n484;
  /*# pemu_top.vhdl:56:17 */
  assign n489 = snap[112]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n491 = n488 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n492 = n489 ? n491 : n488;
  /*# pemu_top.vhdl:56:17 */
  assign n493 = snap[111]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n495 = n492 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n496 = n493 ? n495 : n492;
  /*# pemu_top.vhdl:56:17 */
  assign n497 = snap[110]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n499 = n496 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n500 = n497 ? n499 : n496;
  /*# pemu_top.vhdl:56:17 */
  assign n501 = snap[109]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n503 = n500 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n504 = n501 ? n503 : n500;
  /*# pemu_top.vhdl:56:17 */
  assign n505 = snap[108]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n507 = n504 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n508 = n505 ? n507 : n504;
  /*# pemu_top.vhdl:56:17 */
  assign n509 = snap[107]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n511 = n508 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n512 = n509 ? n511 : n508;
  /*# pemu_top.vhdl:56:17 */
  assign n513 = snap[106]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n515 = n512 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n516 = n513 ? n515 : n512;
  /*# pemu_top.vhdl:56:17 */
  assign n517 = snap[105]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n519 = n516 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n520 = n517 ? n519 : n516;
  /*# pemu_top.vhdl:56:17 */
  assign n521 = snap[104]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n523 = n520 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n524 = n521 ? n523 : n520;
  /*# pemu_top.vhdl:56:17 */
  assign n525 = snap[103]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n527 = n524 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n528 = n525 ? n527 : n524;
  /*# pemu_top.vhdl:56:17 */
  assign n529 = snap[102]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n531 = n528 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n532 = n529 ? n531 : n528;
  /*# pemu_top.vhdl:56:17 */
  assign n533 = snap[101]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n535 = n532 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n536 = n533 ? n535 : n532;
  /*# pemu_top.vhdl:56:17 */
  assign n537 = snap[100]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n539 = n536 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n540 = n537 ? n539 : n536;
  /*# pemu_top.vhdl:56:17 */
  assign n541 = snap[99]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n543 = n540 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n544 = n541 ? n543 : n540;
  /*# pemu_top.vhdl:56:17 */
  assign n545 = snap[98]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n547 = n544 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n548 = n545 ? n547 : n544;
  /*# pemu_top.vhdl:56:17 */
  assign n549 = snap[97]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n551 = n548 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n552 = n549 ? n551 : n548;
  /*# pemu_top.vhdl:56:17 */
  assign n553 = snap[96]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n555 = n552 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n556 = n553 ? n555 : n552;
  /*# pemu_top.vhdl:56:17 */
  assign n564 = snap[143]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n567 = n564 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n569 = snap[142]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n571 = n567 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n572 = n569 ? n571 : n567;
  /*# pemu_top.vhdl:56:17 */
  assign n573 = snap[141]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n575 = n572 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n576 = n573 ? n575 : n572;
  /*# pemu_top.vhdl:56:17 */
  assign n577 = snap[140]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n579 = n576 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n580 = n577 ? n579 : n576;
  /*# pemu_top.vhdl:56:17 */
  assign n581 = snap[139]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n583 = n580 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n584 = n581 ? n583 : n580;
  /*# pemu_top.vhdl:56:17 */
  assign n585 = snap[138]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n587 = n584 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n588 = n585 ? n587 : n584;
  /*# pemu_top.vhdl:56:17 */
  assign n589 = snap[137]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n591 = n588 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n592 = n589 ? n591 : n588;
  /*# pemu_top.vhdl:56:17 */
  assign n593 = snap[136]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n595 = n592 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n596 = n593 ? n595 : n592;
  /*# pemu_top.vhdl:56:17 */
  assign n597 = snap[135]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n599 = n596 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n600 = n597 ? n599 : n596;
  /*# pemu_top.vhdl:56:17 */
  assign n601 = snap[134]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n603 = n600 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n604 = n601 ? n603 : n600;
  /*# pemu_top.vhdl:56:17 */
  assign n605 = snap[133]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n607 = n604 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n608 = n605 ? n607 : n604;
  /*# pemu_top.vhdl:56:17 */
  assign n609 = snap[132]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n611 = n608 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n612 = n609 ? n611 : n608;
  /*# pemu_top.vhdl:56:17 */
  assign n613 = snap[131]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n615 = n612 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n616 = n613 ? n615 : n612;
  /*# pemu_top.vhdl:56:17 */
  assign n617 = snap[130]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n619 = n616 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n620 = n617 ? n619 : n616;
  /*# pemu_top.vhdl:56:17 */
  assign n621 = snap[129]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n623 = n620 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n624 = n621 ? n623 : n620;
  /*# pemu_top.vhdl:56:17 */
  assign n625 = snap[128]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n627 = n624 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n628 = n625 ? n627 : n624;
  /*# pemu_top.vhdl:56:17 */
  assign n629 = snap[127]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n631 = n628 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n632 = n629 ? n631 : n628;
  /*# pemu_top.vhdl:56:17 */
  assign n633 = snap[126]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n635 = n632 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n636 = n633 ? n635 : n632;
  /*# pemu_top.vhdl:56:17 */
  assign n637 = snap[125]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n639 = n636 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n640 = n637 ? n639 : n636;
  /*# pemu_top.vhdl:56:17 */
  assign n641 = snap[124]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n643 = n640 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n644 = n641 ? n643 : n640;
  /*# pemu_top.vhdl:56:17 */
  assign n645 = snap[123]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n647 = n644 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n648 = n645 ? n647 : n644;
  /*# pemu_top.vhdl:56:17 */
  assign n649 = snap[122]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n651 = n648 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n652 = n649 ? n651 : n648;
  /*# pemu_top.vhdl:56:17 */
  assign n653 = snap[121]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n655 = n652 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n656 = n653 ? n655 : n652;
  /*# pemu_top.vhdl:56:17 */
  assign n657 = snap[120]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n659 = n656 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n660 = n657 ? n659 : n656;
  /*# pemu_top.vhdl:56:17 */
  assign n668 = snap[167]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n671 = n668 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n673 = snap[166]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n675 = n671 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n676 = n673 ? n675 : n671;
  /*# pemu_top.vhdl:56:17 */
  assign n677 = snap[165]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n679 = n676 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n680 = n677 ? n679 : n676;
  /*# pemu_top.vhdl:56:17 */
  assign n681 = snap[164]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n683 = n680 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n684 = n681 ? n683 : n680;
  /*# pemu_top.vhdl:56:17 */
  assign n685 = snap[163]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n687 = n684 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n688 = n685 ? n687 : n684;
  /*# pemu_top.vhdl:56:17 */
  assign n689 = snap[162]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n691 = n688 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n692 = n689 ? n691 : n688;
  /*# pemu_top.vhdl:56:17 */
  assign n693 = snap[161]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n695 = n692 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n696 = n693 ? n695 : n692;
  /*# pemu_top.vhdl:56:17 */
  assign n697 = snap[160]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n699 = n696 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n700 = n697 ? n699 : n696;
  /*# pemu_top.vhdl:56:17 */
  assign n701 = snap[159]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n703 = n700 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n704 = n701 ? n703 : n700;
  /*# pemu_top.vhdl:56:17 */
  assign n705 = snap[158]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n707 = n704 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n708 = n705 ? n707 : n704;
  /*# pemu_top.vhdl:56:17 */
  assign n709 = snap[157]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n711 = n708 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n712 = n709 ? n711 : n708;
  /*# pemu_top.vhdl:56:17 */
  assign n713 = snap[156]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n715 = n712 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n716 = n713 ? n715 : n712;
  /*# pemu_top.vhdl:56:17 */
  assign n717 = snap[155]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n719 = n716 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n720 = n717 ? n719 : n716;
  /*# pemu_top.vhdl:56:17 */
  assign n721 = snap[154]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n723 = n720 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n724 = n721 ? n723 : n720;
  /*# pemu_top.vhdl:56:17 */
  assign n725 = snap[153]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n727 = n724 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n728 = n725 ? n727 : n724;
  /*# pemu_top.vhdl:56:17 */
  assign n729 = snap[152]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n731 = n728 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n732 = n729 ? n731 : n728;
  /*# pemu_top.vhdl:56:17 */
  assign n733 = snap[151]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n735 = n732 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n736 = n733 ? n735 : n732;
  /*# pemu_top.vhdl:56:17 */
  assign n737 = snap[150]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n739 = n736 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n740 = n737 ? n739 : n736;
  /*# pemu_top.vhdl:56:17 */
  assign n741 = snap[149]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n743 = n740 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n744 = n741 ? n743 : n740;
  /*# pemu_top.vhdl:56:17 */
  assign n745 = snap[148]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n747 = n744 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n748 = n745 ? n747 : n744;
  /*# pemu_top.vhdl:56:17 */
  assign n749 = snap[147]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n751 = n748 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n752 = n749 ? n751 : n748;
  /*# pemu_top.vhdl:56:17 */
  assign n753 = snap[146]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n755 = n752 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n756 = n753 ? n755 : n752;
  /*# pemu_top.vhdl:56:17 */
  assign n757 = snap[145]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n759 = n756 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n760 = n757 ? n759 : n756;
  /*# pemu_top.vhdl:56:17 */
  assign n761 = snap[144]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n763 = n760 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n764 = n761 ? n763 : n760;
  /*# pemu_top.vhdl:56:17 */
  assign n772 = snap[191]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n775 = n772 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n777 = snap[190]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n779 = n775 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n780 = n777 ? n779 : n775;
  /*# pemu_top.vhdl:56:17 */
  assign n781 = snap[189]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n783 = n780 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n784 = n781 ? n783 : n780;
  /*# pemu_top.vhdl:56:17 */
  assign n785 = snap[188]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n787 = n784 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n788 = n785 ? n787 : n784;
  /*# pemu_top.vhdl:56:17 */
  assign n789 = snap[187]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n791 = n788 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n792 = n789 ? n791 : n788;
  /*# pemu_top.vhdl:56:17 */
  assign n793 = snap[186]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n795 = n792 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n796 = n793 ? n795 : n792;
  /*# pemu_top.vhdl:56:17 */
  assign n797 = snap[185]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n799 = n796 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n800 = n797 ? n799 : n796;
  /*# pemu_top.vhdl:56:17 */
  assign n801 = snap[184]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n803 = n800 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n804 = n801 ? n803 : n800;
  /*# pemu_top.vhdl:56:17 */
  assign n805 = snap[183]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n807 = n804 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n808 = n805 ? n807 : n804;
  /*# pemu_top.vhdl:56:17 */
  assign n809 = snap[182]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n811 = n808 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n812 = n809 ? n811 : n808;
  /*# pemu_top.vhdl:56:17 */
  assign n813 = snap[181]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n815 = n812 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n816 = n813 ? n815 : n812;
  /*# pemu_top.vhdl:56:17 */
  assign n817 = snap[180]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n819 = n816 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n820 = n817 ? n819 : n816;
  /*# pemu_top.vhdl:56:17 */
  assign n821 = snap[179]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n823 = n820 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n824 = n821 ? n823 : n820;
  /*# pemu_top.vhdl:56:17 */
  assign n825 = snap[178]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n827 = n824 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n828 = n825 ? n827 : n824;
  /*# pemu_top.vhdl:56:17 */
  assign n829 = snap[177]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n831 = n828 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n832 = n829 ? n831 : n828;
  /*# pemu_top.vhdl:56:17 */
  assign n833 = snap[176]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n835 = n832 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n836 = n833 ? n835 : n832;
  /*# pemu_top.vhdl:56:17 */
  assign n837 = snap[175]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n839 = n836 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n840 = n837 ? n839 : n836;
  /*# pemu_top.vhdl:56:17 */
  assign n841 = snap[174]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n843 = n840 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n844 = n841 ? n843 : n840;
  /*# pemu_top.vhdl:56:17 */
  assign n845 = snap[173]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n847 = n844 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n848 = n845 ? n847 : n844;
  /*# pemu_top.vhdl:56:17 */
  assign n849 = snap[172]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n851 = n848 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n852 = n849 ? n851 : n848;
  /*# pemu_top.vhdl:56:17 */
  assign n853 = snap[171]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n855 = n852 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n856 = n853 ? n855 : n852;
  /*# pemu_top.vhdl:56:17 */
  assign n857 = snap[170]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n859 = n856 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n860 = n857 ? n859 : n856;
  /*# pemu_top.vhdl:56:17 */
  assign n861 = snap[169]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n863 = n860 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n864 = n861 ? n863 : n860;
  /*# pemu_top.vhdl:56:17 */
  assign n865 = snap[168]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n867 = n864 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n868 = n865 ? n867 : n864;
  /*# pemu_top.vhdl:105:17 */
  assign n870 = armed ? 1'b0 : armed;
  /*# pemu_top.vhdl:105:17 */
  assign n873 = armed ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:105:17 */
  assign n874 = {n140, n244, n348, n452, n556, n660, n764, n868};
  /*# pemu_top.vhdl:105:17 */
  assign n875 = armed ? n874 : grp;
  /*# pemu_top.vhdl:103:17 */
  assign n877 = n36 ? 1'b1 : n870;
  /*# pemu_top.vhdl:103:17 */
  assign n879 = n36 ? 1'b0 : n873;
  /*# pemu_top.vhdl:103:17 */
  assign n881 = n36 ? grp : n875;
  /*# pemu_top.vhdl:113:39 */
  assign n882 = grp[39:35]; // extract
  /*# pemu_top.vhdl:113:29 */
  assign n883 = {11'b0, n882};  // uext
  /*# pemu_top.vhdl:113:53 */
  assign n884 = grp[34:30]; // extract
  /*# pemu_top.vhdl:113:48 */
  assign n885 = {11'b0, n884};  // uext
  /*# pemu_top.vhdl:113:48 */
  assign n886 = n883 + n885;
  /*# pemu_top.vhdl:113:62 */
  assign n887 = grp[29:25]; // extract
  /*# pemu_top.vhdl:113:57 */
  assign n888 = {11'b0, n887};  // uext
  /*# pemu_top.vhdl:113:57 */
  assign n889 = n886 + n888;
  /*# pemu_top.vhdl:113:71 */
  assign n890 = grp[24:20]; // extract
  /*# pemu_top.vhdl:113:66 */
  assign n891 = {11'b0, n890};  // uext
  /*# pemu_top.vhdl:113:66 */
  assign n892 = n889 + n891;
  /*# pemu_top.vhdl:114:32 */
  assign n893 = grp[19:15]; // extract
  /*# pemu_top.vhdl:114:27 */
  assign n894 = {11'b0, n893};  // uext
  /*# pemu_top.vhdl:114:27 */
  assign n895 = n892 + n894;
  /*# pemu_top.vhdl:114:41 */
  assign n896 = grp[14:10]; // extract
  /*# pemu_top.vhdl:114:36 */
  assign n897 = {11'b0, n896};  // uext
  /*# pemu_top.vhdl:114:36 */
  assign n898 = n895 + n897;
  /*# pemu_top.vhdl:114:50 */
  assign n899 = grp[9:5]; // extract
  /*# pemu_top.vhdl:114:45 */
  assign n900 = {11'b0, n899};  // uext
  /*# pemu_top.vhdl:114:45 */
  assign n901 = n898 + n900;
  /*# pemu_top.vhdl:114:59 */
  assign n902 = grp[4:0]; // extract
  /*# pemu_top.vhdl:114:54 */
  assign n903 = {11'b0, n902};  // uext
  /*# pemu_top.vhdl:114:54 */
  assign n904 = n901 + n903;
  /*# pemu_top.vhdl:115:34 */
  assign n906 = hits + 16'b0000000000000001;
  /*# pemu_top.vhdl:112:17 */
  assign n907 = ev ? n904 : code;
  /*# pemu_top.vhdl:112:17 */
  assign n908 = ev ? n906 : hits;
  /*# pemu_top.vhdl:119:49 */
  assign n909 = addr[7:6]; // extract
  /*# pemu_top.vhdl:120:26 */
  assign n911 = {15'b0, addr};  // uext
  /*# pemu_top.vhdl:121:25 */
  assign n913 = n911 == 31'b0000000000000001000000000000000;
  /*# pemu_top.vhdl:122:25 */
  assign n915 = n911 == 31'b0000000000000001000000000000001;
  /*# pemu_top.vhdl:123:25 */
  assign n917 = n911 == 31'b0000000000000001000000000000010;
  /*# pemu_top.vhdl:124:25 */
  assign n919 = n911 == 31'b0000000000000001000000000000011;
  /*# pemu_top.vhdl:120:21 */
  assign n920 = {n919, n917, n915, n913};
  /*# pemu_top.vhdl:120:21 */
  always @*
    case (n920)
      4'b1000: n923 = hits;
      4'b0100: n923 = code;
      4'b0010: n923 = scratch;
      4'b0001: n923 = 16'b1100000100001100;
      default: n923 = 16'b0000000000000000;
    endcase
  /*# pemu_top.vhdl:117:17 */
  assign n924 = re ? prog_sel : from_prog;
  /*# pemu_top.vhdl:117:17 */
  assign n925 = re ? n909 : bank;
  /*# pemu_top.vhdl:117:17 */
  assign n926 = re ? n923 : reg_dat;
  /*# pemu_top.vhdl:89:13 */
  assign n928 = n30 ? 1'b0 : n924;
  /*# pemu_top.vhdl:89:13 */
  assign n929 = n30 ? bank : n925;
  /*# pemu_top.vhdl:89:13 */
  assign n930 = n30 ? reg_dat : n926;
  /*# pemu_top.vhdl:89:13 */
  assign n932 = n30 ? 16'b0000000000000000 : n34;
  /*# pemu_top.vhdl:89:13 */
  assign n934 = n30 ? 16'b0000000000000000 : n907;
  /*# pemu_top.vhdl:89:13 */
  assign n936 = n30 ? 16'b0000000000000000 : n908;
  /*# pemu_top.vhdl:89:13 */
  assign n938 = n30 ? 1'b0 : n877;
  /*# pemu_top.vhdl:89:13 */
  assign n940 = n30 ? 1'b0 : n879;
  /*# pemu_top.vhdl:89:13 */
  assign n941 = n30 ? grp : n881;
  /*# pemu_top.vhdl:132:20 */
  assign n953 = 2'b11 - bank;
  /*# pemu_top.vhdl:132:26 */
  assign n956 = from_prog ? n970 : reg_dat;
  /*# pemu_top.vhdl:134:26 */
  assign n958 = {7'b0000000, miso};
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n961 <= n928;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n962 <= n929;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n963 <= n930;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n964 <= n932;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n965 <= n934;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n966 <= n936;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n967 <= n938;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n968 <= n940;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n969 <= n941;
  /*# pemu_top.vhdl:132:20 */
  assign n970 = prdata[n953 * 16 +: 16]; //(Bmux)
endmodule

