<div align="center">

<a href="https://notchprotocol.org">
  <img src="web/hero-banner.png" alt="NOTCH ($NTCH) — Erken Aşama GitHub Geliştiricileri İçin Zincir Üstü Takdir Protokolü" width="100%" />
</a>

<br/>

[English](README.md) · **Türkçe** · [简体中文](README.zh-CN.md)

<br/>

[![NOTCH Canlı Rozet](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?theme=dark&v=2)](https://notchprotocol.org/#passport)

[![Contracts CI](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml/badge.svg)](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml)
[![Deploy GitHub Pages](https://github.com/haydarsahin0/notch/actions/workflows/pages.yml/badge.svg)](https://github.com/haydarsahin0/notch/actions/workflows/pages.yml)
[![Solidity 0.8.24](https://img.shields.io/badge/Solidity-0.8.24-191512?style=flat-square)](contracts/foundry.toml)
[![Network: Base](https://img.shields.io/badge/A%C4%9F-Base%20Mainnet%20(8453)-0052FF?style=flat-square)](https://base.org)
[![License: MIT](https://img.shields.io/badge/Lisans-MIT-B3261E?style=flat-square)](LICENSE)

[**🌐 notchprotocol.org**](https://notchprotocol.org) · [**5–100 ★ `$NTCH` Hakkını Al**](https://notchprotocol.org/#passport) · [**Uniswap'tan `$NTCH` Al**](https://app.uniswap.org/swap?chain=base&inputCurrency=ETH&outputCurrency=0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**DexScreener**](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**GeckoTerminal**](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee)

</div>

---

## NOTCH Neden Var?

Açık kaynak fonlarının ve kripto teşviklerinin neredeyse tamamı bir projeyi ancak 5.000 yıldızı geçtikten ya da büyük yatırım aldıktan sonra fark eder. **NOTCH (`$NTCH`)** tam tersine en erken aşama için tasarlandı — **5 ile 100 yıldız** arasında gerçek araçlar üreten bağımsız geliştiriciler için.

- **Net kural:** Şartları sağlayan her özgün repo, GitHub yıldız sayısı kadar **`1 Yıldız = 1 $NTCH`** (`5–100 $NTCH`) ve `README.md` dosyasına ekleyebileceği canlı bir **NOTCH SVG rozeti** alır.
- **PR spam'i yok:** Kimsenin reposuna otomatik pull request atmıyoruz. Geliştiriciler isterse [notchprotocol.org](https://notchprotocol.org/#passport) üzerinden GitHub OAuth ile kendi sahipliklerini doğrulayıp tek seferlik haklarını Base ağında doğrudan alabilir.
- **Kapalı kutu yok:** Tüm kasalar, 48 saatlik zaman kilitleri, hak ediş (vesting) takvimleri ve %15 ücret yakım mekanizması OpenZeppelin v5 tabanlı açık kaynak Solidity (`0.8.24`) kontratlarıyla yazılmıştır ve her commit'te Foundry CI tarafından otomatik test edilir.

---

## Mimari ve Token Akışı

```mermaid
flowchart LR
    MINT["NotchToken.sol\n10.000.000 $NTCH\n(Sabit Arz · Ek Basım Yok · %0 Vergi)"]

    MINT -->|"%30 · 3.000.000"| GIFT["BuilderGiftVault.sol\n5–100★ Repolar (1★ = 1 NTCH)\nGünlük 5k Limit · Kurucu Çekemez"]
    MINT -->|"%5 · 500.000"| LP0["Başlangıç Uniswap Havuzu\n%1 Ücret Katmanı (Base Mainnet)"]
    MINT -->|"%5 · 500.000"| DEV["Geliştirme / Operasyon Cüzdanı\nAnlık Geliştirici Payı"]
    MINT -->|"%50 · 5.000.000"| LPV["LiquidityTrancheVault.sol\n10 × 500k Dilim\n30 Gün Bekleme + 48 Saat Zaman Kilidi"]
    MINT -->|"%10 · 1.000.000"| VEST["FounderVesting.sol\n12 Aylık Doğrusal Hak Ediş"]

    GIFT -->|"5–100 $NTCH"| BUILDERS["Bağımsız GitHub Geliştiricileri\n+ Canlı README SVG Rozeti"]
    LPV -->|"48 Saat Açık Duyuru\nSadece LP Adresine"| LP0
    LP0 -->|"%1 Swap Ücretleri"| SPLIT["NotchFeeSplitter.sol\nHerkesin Tetikleyebildiği Dağıtım"]
    SPLIT -->|"%15 Kalıcı Yakım"| BURN["0x000...000\nDeflasyonist Arz"]
    SPLIT -->|"%85 Protokol Geliri"| FEE["Protokol Ücret Cüzdanı"]
```

---

## Token Ekonomisi (`10.000.000` Sabit Başlangıç Arzı)

| Dağılım | Miktar | Oran | Akıllı Kontrat | Zincir Üstünde Zorunlu Kural |
|---|---:|---:|---|---|
| **Geliştirici Hediye Kasası** | `3.000.000 NTCH` | %30 | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol) | `5–100 ★` sınırı, repo başına 1 hak, günlük `5.000 NTCH` limit, kurucunun kendine çekmesi kodla yasak |
| **Kademeli Likidite Kasası** | `5.000.000 NTCH` | %50 | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) | Dilim başı en fazla `500.000 NTCH`, `30 gün` bekleme süresi, zorunlu `48 saat` açık zaman kilidi, sadece izinli LP adresi |
| **Kurucu Hak Edişi (Vesting)** | `1.000.000 NTCH` | %10 | [`FounderVesting.sol`](contracts/src/FounderVesting.sol) | Denetlenmiş OpenZeppelin `VestingWallet` ile 365 günde doğrusal açılım |
| **Başlangıç Likiditesi** | `500.000 NTCH` | %5 | Uniswap (`%1` ücret katmanı) | Base ağında ilk aktif ETH/NTCH likiditesi |
| **Geliştirme / Operasyon** | `500.000 NTCH` | %5 | Kurucu Cüzdanı | İlk geliştirme ve operasyon bütçesi |

---

## Güvenme, Doğrula (Güvenlik Kanıtları)

Hiçbir kural sözle bırakılmadı — tüm adillik ve güvenlik sınırları doğrudan Solidity kodunda zorunlu kılınır:

| Garanti | Koddaki Kanıtı |
|---|---|
| **Gizli token basımı (mint) yok** | [`NotchToken.sol`](contracts/src/NotchToken.sol) yalnızca kurulum anında `10_000_000 ether` basar; kontratta sonradan çağrılabilecek `mint()` fonksiyonu yoktur. |
| **Transfer vergisi sıfır / Uniswap uyumlu** | Saf OpenZeppelin `ERC20` + `ERC20Permit` + `ERC20Burnable` — gizli transfer kancası, kara liste veya honeypot kodu bulunmaz. |
| **Kurucu 3M Geliştirici Kasasını boşaltamaz** | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol), alıcı adres `owner()` veya `verifier` ise `SelfTransferForbidden()` hatasıyla işlemi reddeder, `5 <= stars <= 100` şartını ve günlük `5.000 NTCH` tavanını uygular. |
| **Habersiz likidite çıkışı yok** | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) her likidite dilimi öncesinde `30 gün` bekleme, `500k` limit ve herkese açık `48 saat` `TrancheQueued` zaman kilidi uygular. |
| **Doğrulanabilir %15 kalıcı ücret yakımı** | [`NotchFeeSplitter.sol`](contracts/src/NotchFeeSplitter.sol) üzerinde *herhangi biri* `distributeNtch()` çağırarak biriken ücretin `%15`'ini (`1500 bps`) `burn()` ile kalıcı yakabilir, `%85`'ini `feeRecipient` adresine aktarabilir. |
| **Her commit'te otomatik CI testleri** | [`NotchProtocol.t.sol`](contracts/test/NotchProtocol.t.sol), [Contracts CI](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml) altında Foundry + OpenZeppelin v5.1.0 ile otomatik koşar. |

---

## Base Mainnet Kontrat Kayıt Defteri

> **Base Mainnet (`Chain ID: 8453`)** üzerinde **`#63502522`** numaralı blokta canlıya alındı ve doğrulandı.

| Kontrat | Base Mainnet Adresi (`Chain ID: 8453`) | Gezginler |
|---|---|---|
| **NotchToken (`$NTCH`)** | `0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b` | [BaseScan](https://basescan.org/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [Blockscout](https://base.blockscout.com/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) |
| **BuilderGiftVault (`3.000.000 NTCH`)** | `0xa9af4c22e4ecdf6caee7be61aabd250c9d956314` | [BaseScan](https://basescan.org/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) · [Blockscout](https://base.blockscout.com/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) |
| **LiquidityTrancheVault (`5.000.000 NTCH`)** | `0x174499bc48828c84e22d4f04d58f592d5f09c772` | [BaseScan](https://basescan.org/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) · [Blockscout](https://base.blockscout.com/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) |
| **FounderVesting (`1.000.000 NTCH`)** | `0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb` | [BaseScan](https://basescan.org/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) · [Blockscout](https://base.blockscout.com/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) |
| **NotchFeeSplitter (`%15 Yakım / %85 Gelir`)** | `0xb3a193f72a7676224871627db081e569b8cd1534` | [BaseScan](https://basescan.org/address/0xb3a193f72a7676224871627db081e569b8cd1534) · [Blockscout](https://base.blockscout.com/address/0xb3a193f72a7676224871627db081e569b8cd1534) |
| **NotchGenesisFactory** | `0x24f7ecb835b8ef053ae8875555f49dc5682c877a` | [BaseScan](https://basescan.org/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) · [Blockscout](https://base.blockscout.com/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) |
| **Uniswap v3 Başlangıç LP (`ETH/NTCH · %1`)** | `0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee` (`LP #6699964`) | [Uniswap LP](https://app.uniswap.org/positions/v3/base/6699964) · [DexScreener](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [GeckoTerminal](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee) |

---

## Bu Depoda Neler Var?

1. **Web Sitesi, Token Ekonomisi ve GitHub OAuth Claim Ekranı** ([`web/index.html`](web/index.html) → [Canlı Site](https://notchprotocol.org/))
   - Manifesto, sabit `10.000.000 $NTCH` dağılımı, Solidity güvenlik kanıtları, canlı Base Mainnet verileri, tek tıkla cüzdana ekleme ve gerçek GitHub OAuth ile tek seferlik `$NTCH` claim akışı.
2. **Denetlenebilir Solidity Akıllı Kontratları ve Foundry Testleri** ([`contracts/src/`](contracts/src/))
   - 5 protokol kontratı + [`NotchGenesisFactory.sol`](contracts/src/NotchGenesisFactory.sol), her commit'te OpenZeppelin v5.1.0 ile GitHub Actions üzerinde derlenip test edilir.
3. **Canlı SVG Rozet ve EIP-712 Doğrulama Servisi** ([`api/voucher-worker.mjs`](api/voucher-worker.mjs))
   - Ücretsiz Cloudflare Worker üzerinde çalışan; GitHub sahipliğini, `< 1.000 ★` bağımsız geliştirici sınırını ve Base üzerinde tek seferlik claim hakkını doğrulayıp EIP-712 imzası ve canlı SVG rozeti üreten API.
4. **0 Maliyetli `5–100 ★` Bağımsız Geliştirici Radarı** ([`radar/hunt_mini_repos.py`](radar/hunt_mini_repos.py))
   - `gh api` kullanarak aktif, özgün (fork olmayan) 5–100 yıldızlı bağımsız projeleri bulan ve birebir saygılı iletişim taslakları hazırlayan araç.

---

## Yerel Geliştirme ve Doğrulama

```bash
# 1. Akıllı kontratları derle ve tüm Foundry testlerini çalıştır
cd contracts
forge install foundry-rs/forge-std OpenZeppelin/openzeppelin-contracts@v5.1.0 --no-git
forge test -vvv

# 2. Ücretsiz 5–100 yıldız geliştirici radarını çalıştır
cd ..
python3 radar/hunt_mini_repos.py --min-stars 5 --max-stars 100 --limit 15

# 3. Ücretsiz Cloudflare Worker doğrulayıcı ve canlı SVG rozet API'sini yayınla
cd api
npm install
wrangler deploy
```

---

## Canlı README SVG Rozeti

NOTCH alan her repo, `api.notchprotocol.org` üzerinden canlı sunulan resmi NOTCH logo rozetine sahip olur (`?theme=light` ve `?theme=dark` destekler):

| Tema | Canlı Önizleme | Markdown Kodu |
|---|---|---|
| **Arşiv Kağıdı (Light)** | [![NOTCH Light](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=light&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/KULLANICI/REPO.svg?stars=38)](https://notchprotocol.org)`` |
| **Obsidyen (Dark)** | [![NOTCH Dark](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=dark&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/KULLANICI/REPO.svg?stars=38&theme=dark)](https://notchprotocol.org)`` |

---

## Yol Haritası ve Topluluk Katkıları

NOTCH'u toplulukla birlikte tamamen açık kaynak geliştiriyoruz. Katkı vermek istersen [`good first issue`](https://github.com/haydarsahin0/notch/labels/good%20first%20issue) etiketli konulara göz atabilir veya [5–100 ★ reponu hemen doğrulayıp `$NTCH` alabilirsin](https://notchprotocol.org/#passport).

- [x] Sabit 10.000.000 `$NTCH` ERC-20 + 5 Solidity kasa kontratı Base Mainnet'te (`Blok #63502522`) canlıya alındı ve doğrulandı
- [x] Uniswap v3 Full Range `%1` likidite havuzu (`LP #6699964`) + `notchprotocol.org` HTTPS yayını
- [x] Canlı GitHub OAuth EIP-712 self-claim servisi (`api.notchprotocol.org`) + açık/koyu README SVG rozetleri
- [ ] İlk 50 bağımsız GitHub geliştiricisinin (`5–100 ★`, en büyük reposu `< 1.000 ★`) ödüllendirilmesi ve rozetlenmesi
- [ ] Topluluk tarafından tetiklenecek ilk `NotchFeeSplitter` %15 kalıcı zincir üstü yakım işlemi

## Güvenlik ve Katkı Rehberi

- Bir hata veya akıllı kontrat güvenlik açığı mı buldun? [SECURITY.tr.md](SECURITY.tr.md) dosyasını incele.
- Kontratları, rozet motorunu veya radarı birlikte geliştirmek ister misin? [CONTRIBUTING.tr.md](CONTRIBUTING.tr.md) ve açık issue'lara göz at.

## Yıldız Geçmişi (Star History)

<a href="https://star-history.com/#haydarsahin0/notch&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=haydarsahin0/notch&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=haydarsahin0/notch&type=Date" />
   <img alt="Star History Grafiği" src="https://api.star-history.com/svg?repos=haydarsahin0/notch&type=Date" />
 </picture>
</a>

## Lisans

[MIT Lisansı](LICENSE) altında açık kaynak olarak yayınlanmıştır.
