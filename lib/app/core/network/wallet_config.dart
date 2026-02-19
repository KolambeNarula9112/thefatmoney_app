Future<String> getWalletUrl(
    {required String userId,
    required String currency,
    required String group,
    required String endDate,
    required String startDate}) async {
  var url =
      "https://reporting-api-jb667k7zaq-em.a.run.app/api/tenant/4b4c2dfb-f4df-4956-a055-89787e74cd4a/reports/getbalances?filter[PartnerId]=${userId}&filter[currency]=${currency}&filter[DateRange]=${startDate}&filter[DateRange]=${endDate}&group=${group}&includePrevious=true";
  return url;
}

String walletHostURL = "https://reporting-api-jb667k7zaq-em.a.run.app/api";
String tenantId="4b4c2dfb-f4df-4956-a055-89787e74cd4a";
String walletBaseUrl = "$walletHostURL/tenant/$tenantId";



