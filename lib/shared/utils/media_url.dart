/// Images shipped with the app (demo content) are referenced by their asset
/// path; CMS uploads by a path relative to the CMS host.
bool isAssetImage(String url) => url.startsWith('assets/');

/// Full image URL of a CMS media `url`; asset paths stay as they are.
String resolveMediaUrl(String url, String baseUrl) =>
    isAssetImage(url) ? url : baseUrl + url;
