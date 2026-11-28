[English](CONTRIBUTING.md) · **Türkçe** · [简体中文](CONTRIBUTING.zh-CN.md)

# NOTCH (`$NTCH`) Katkı Rehberi

Akıllı kontratlara, Base RPC takip paneline, canlı README SVG rozet servisine ve geliştirici radarına her türlü katkı açıktır.

## Temel İlkeler

1. **Akıllı Kontratlar (`contracts/src/`):**
   - `NotchToken.sol` kontratını kesinlikle transfer vergisinden, kara listeden ve deploy sonrası `mint()` fonksiyonlarından uzak tutun.
   - Her durum geçişi veya hata (revert) senaryosu için `contracts/test/NotchProtocol.t.sol` içine Foundry birim testleri ekleyin.
   - Pull request açmadan önce `forge test -vvv` komutunu çalıştırıp tüm testlerin geçtiğini doğrulayın.
2. **Web Arayüzü (`web/`):**
   - `web/index.html` ve `web/panel.html` dosyalarını harici build bağımlılığı olmayan, GitHub Pages ve mobil Web3 tarayıcılarıyla tam uyumlu statik dosyalar olarak koruyun.
3. **Geliştirici İletişimi ve Radar (`radar/`):**
   - Asla otomatik PR veya Issue spam scriptleri eklemeyin. Tüm geliştirici iletişimi tamamen gönüllü ve birebir olmalıdır.
