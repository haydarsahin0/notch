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
[![Ağ: Base](https://img.shields.io/badge/A%C4%9F-Base%20Mainnet%20(8453)-0052FF?style=flat-square)](https://base.org)
[![Lisans: MIT](https://img.shields.io/badge/Lisans-MIT-B3261E?style=flat-square)](LICENSE)

[**🌐 notchprotocol.org**](https://notchprotocol.org) · [**5–100 ★ `$NTCH` Hakkını Al**](https://notchprotocol.org/#passport) · [**Uniswap v3'ten Al**](https://app.uniswap.org/swap?chain=base&inputCurrency=ETH&outputCurrency=0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**DexScreener**](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**GeckoTerminal**](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee)

</div>

> [!TIP]
> **5 ile 100 yıldız arası özgün bir repon mu var?** [**notchprotocol.org/#passport**](https://notchprotocol.org/#passport) üzerinden GitHub OAuth ile 20 saniyede doğrula, Base Mainnet'te **`1 Yıldız = 1 $NTCH`** hakkını ve canlı README SVG rozetini ücretsiz al. PR spam'i yok, VC kapıcısı yok.

---

## Canlı Ürün Vitrini

<table>
  <tr>
    <td width="50%" align="center">
      <a href="https://notchprotocol.org">
        <img src="web/preview-dapp.png" alt="NOTCH v2.2 Fırtına Bulutları, Canlı Yağmur ve Dolan Su Ana Ekranı" width="100%" />
      </a>
      <sub><b>Canlı Yağmur &amp; Dolan Su Ana Ekranı (v2.2)</b> · Satoshi Tipografi &amp; Canlı Base RPC</sub>
    </td>
    <td width="50%" align="center">
      <a href="https://notchprotocol.org/#manifesto">
        <img src="web/preview-manifesto.png" alt="NOTCH Kaydırınca Dönüşen Beyaz Kapsül Header ve 3D Arşiv Plakaları" width="100%" />
      </a>
      <sub><b>Dönüşen Header &amp; 3D Plakalar</b> · Canlı Bölüm Grafiği &amp; Arşiv Kuralları</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <a href="https://notchprotocol.org">
        <img src="web/preview-wallet.png" alt="Yerel EIP-6963 Base Cüzdan Bağlantısı" width="100%" />
      </a>
      <sub><b>EIP-6963 Base Cüzdanı</b> · Otomatik Base &amp; Logolu Bakiyeler</sub>
    </td>
    <td width="50%" align="center">
      <a href="https://notchprotocol.org">
        <img src="web/preview-swap.png" alt="Site İçi Uniswap v3 ETH -> NTCH Alım Ekranı" width="100%" />
      </a>
      <sub><b>Site İçi Uniswap v3 Alım</b> · Akıcı Sayaçlı QuoterV2 &amp; Tek İşlem</sub>
    </td>
  </tr>
</table>

---

## Buradan Başla

<table>
  <tr>
    <td width="50%" valign="top">
      <sub>01 / AKILLI KONTRATLAR</sub>
      <h3><a href="contracts/src/">Denetlenebilir Solidity Kasaları</a></h3>
      <p>5 OpenZeppelin v5 kontratı + <code>NotchGenesisFactory</code>. Sabit 10M arz, %0 vergi, %90 zincir üstü kilitli, %15 kalıcı ücret yakımı ve her commit'te otomatik Foundry CI testleri.</p>
      <p><a href="contracts/src/"><b>Solidity kodlarını incele →</b></a></p>
    </td>
    <td width="50%" valign="top">
      <sub>02 / CANLI DAPP, STÜDYO &amp; YAKIM</sub>
      <h3><a href="https://notchprotocol.org">notchprotocol.org</a></h3>
      <p>Sıfır bağımlılıklı Apple Liquid Glass arayüz: <strong>girişsiz 2K Builder Pasaport Kart Stüdyosu</strong>, EIP-6963 Base cüzdanı, site içi Uniswap v3 alımı, <strong>herkese açık %15 Burn Konsolu</strong> ve %0 vergili <code>$NTCH</code> destekli <strong>Quiet Builders Vitrini</strong>.</p>
      <p><a href="https://notchprotocol.org/#card-studio"><b>Pasaport kartını oluştur →</b></a></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <sub>03 / DOĞRULAYICI &amp; ROZET API</sub>
      <h3><a href="api/voucher-worker.mjs">Canlı SVG Rozet &amp; EIP-712 Servisi</a></h3>
      <p><code>api.notchprotocol.org</code> üzerinde çalışan ücretsiz Cloudflare Worker: GitHub sahiplik doğrulaması, canlı Base <code>eth_call</code> ön-simülasyonu ve arşiv SVG rozet üretimi.</p>
      <p><a href="api/voucher-worker.mjs"><b>Worker kodunu oku →</b></a></p>
    </td>
    <td width="50%" valign="top">
      <sub>04 / BÜYÜME &amp; GELİŞTİRİCİ RADARI</sub>
      <h3><a href="https://github.com/haydarsahin0/notch-x-algorithm">NOTCH X Algoritma Motoru</a></h3>
      <p><code>@haydarvibe</code> için geliştirilen 0 TL GitHub → X <code>5–100 ★</code> geliştirici radarı, yapay zeka klişesi denetleyicisi ve kapalı döngü büyüme hafızası.</p>
      <p><a href="https://github.com/haydarsahin0/notch-x-algorithm"><b>Büyüme motorunu incele →</b></a></p>
    </td>
  </tr>
</table>

---

## Mimari ve Token Akışı

<p align="center">
  <img src="web/launch-flowchart.png" alt="NOTCH ($NTCH) Zincir Üstü Mimari, Kilitli Kasalar ve %15 Kalıcı Yakım Akışı" width="100%" />
</p>

<details>
<summary><b>Mermaid Diyagram Kaynağını Göster</b></summary>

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

</details>

---

## Token Ekonomisi (`10.000.000` Sabit Başlangıç Arzı)

| Dağılım | Miktar | Oran | Akıllı Kontrat | Zincir Üstünde Zorunlu Kural |
|---|---:|---:|---|---|
| **Geliştirici Hediye Kasası** | `3.000.000 NTCH` | %30 | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol) | `5–100 ★` sınırı, repo başına 1 hak, günlük `5.000 NTCH` limit, kurucu çekemez |
| **Kademeli Likidite Kasası** | `5.000.000 NTCH` | %50 | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) | Dilim başı max `500.000 NTCH`, `30 gün` bekleme, `48 saat` zaman kilidi, sadece LP adresi |
| **Kurucu Hak Edişi** | `1.000.000 NTCH` | %10 | [`FounderVesting.sol`](contracts/src/FounderVesting.sol) | Denetlenmiş OpenZeppelin `VestingWallet` ile 365 günde doğrusal açılım |
| **Başlangıç Likiditesi** | `500.000 NTCH` | %5 | Uniswap v3 (`%1` Full Range) | Aktif Base ETH/NTCH havuzu (`LP #6699964`) |
| **Geliştirme / Operasyon** | `500.000 NTCH` | %5 | Kurucu Cüzdanı | İlk geliştirici hediyeleri ve operasyon bütçesi |

---

## Güvenme, Doğrula (Güvenlik Kanıtları)

| Garanti | Koddaki Kanıtı |
|---|---|
| **Gizli token basımı yok** | [`NotchToken.sol`](contracts/src/NotchToken.sol) yalnızca kurulumda `10_000_000 ether` basar; `mint()` fonksiyonu yoktur. |
| **Transfer vergisi sıfır / DEX uyumlu** | Saf OpenZeppelin `ERC20` + `ERC20Permit` + `ERC20Burnable` — gizli kanca, kara liste veya honeypot kodu yok. |
| **Kurucu 3M Hediye Kasasını çekemez** | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol), `recipient == owner()` veya `verifier` ise `SelfTransferForbidden()` ile reddeder. |
| **Habersiz likidite çıkışı yok** | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) `30 gün` bekleme, `500k` limit ve `48 saat` açık zaman kilidi uygular. |
| **Herkesin tetikleyebildiği %15 yakım** | *Herhangi biri* [`NotchFeeSplitter.sol`](contracts/src/NotchFeeSplitter.sol) üzerinde `distributeNtch()` çağırıp `%15`'i kalıcı yakabilir. |
| **Her commit'te Foundry CI** | [`NotchProtocol.t.sol`](contracts/test/NotchProtocol.t.sol) her güncellemede [Contracts CI](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml) altında koşar. |

---

## Base Mainnet Kontrat Kayıt Defteri (`Chain ID: 8453` · Blok `#63502522`)

| Kontrat | Base Mainnet Adresi | Gezginler |
|---|---|---|
| **NotchToken (`$NTCH`)** | `0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b` | [BaseScan](https://basescan.org/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [Blockscout](https://base.blockscout.com/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) |
| **BuilderGiftVault (`3M`)** | `0xa9af4c22e4ecdf6caee7be61aabd250c9d956314` | [BaseScan](https://basescan.org/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) · [Blockscout](https://base.blockscout.com/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) |
| **LiquidityTrancheVault (`5M`)** | `0x174499bc48828c84e22d4f04d58f592d5f09c772` | [BaseScan](https://basescan.org/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) · [Blockscout](https://base.blockscout.com/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) |
| **FounderVesting (`1M`)** | `0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb` | [BaseScan](https://basescan.org/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) · [Blockscout](https://base.blockscout.com/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) |
| **NotchFeeSplitter (`%15 Burn`)** | `0xb3a193f72a7676224871627db081e569b8cd1534` | [BaseScan](https://basescan.org/address/0xb3a193f72a7676224871627db081e569b8cd1534) · [Blockscout](https://base.blockscout.com/address/0xb3a193f72a7676224871627db081e569b8cd1534) |
| **NotchGenesisFactory** | `0x24f7ecb835b8ef053ae8875555f49dc5682c877a` | [BaseScan](https://basescan.org/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) · [Blockscout](https://base.blockscout.com/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) |
| **Uniswap v3 Başlangıç LP (`%1`)** | `0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee` (`LP #6699964`) | [Uniswap](https://app.uniswap.org/positions/v3/base/6699964) · [DexScreener](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [GeckoTerminal](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee) |

---

## Canlı README SVG Rozetleri

NOTCH alan her repo `api.notchprotocol.org` üzerinden canlı sunulan resmi NOTCH logo rozetine sahip olur (`?theme=light` ve `?theme=dark`):

| Tema | Canlı Önizleme | Markdown Kodu |
|---|---|---|
| **Arşiv Kağıdı (Light)** | [![NOTCH Light](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=light&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/KULLANICI/REPO.svg?stars=38)](https://notchprotocol.org)`` |
| **Obsidyen (Dark)** | [![NOTCH Dark](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=dark&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/KULLANICI/REPO.svg?stars=38&theme=dark)](https://notchprotocol.org)`` |

Okuyucunun renk tercihine uyum sağlamak için üç URL’de de `OWNER` ve `REPO` alanlarını değiştirin. `stars` parametresini belirtmezseniz rozet güncel yıldız sayısını gösterir. Yedek görsel varsayılan açık temayı kullanır.

```html
<a href="https://notchprotocol.org/#passport">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.notchprotocol.org/badge/OWNER/REPO.svg?theme=dark">
    <source media="(prefers-color-scheme: light)" srcset="https://api.notchprotocol.org/badge/OWNER/REPO.svg?theme=light">
    <img src="https://api.notchprotocol.org/badge/OWNER/REPO.svg" alt="Bu deponun NOTCH rozeti">
  </picture>
</a>
```

---

<details>
<summary><b>Yerel Geliştirme, Foundry Testleri ve Worker Yayını Komutları</b></summary>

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

</details>

---

## Yol Haritası ve Topluluk Katkıları

NOTCH'u toplulukla açık geliştiriyoruz. [`good first issue`](https://github.com/haydarsahin0/notch/labels/good%20first%20issue) konularına, [CONTRIBUTING.tr.md](CONTRIBUTING.tr.md) / [SECURITY.tr.md](SECURITY.tr.md) rehberlerine göz at veya [5–100 ★ reponu hemen doğrula](https://notchprotocol.org/#passport).

- [x] Sabit `10.000.000 $NTCH` ERC-20 + 5 Solidity kasa kontratı Base Mainnet'te (`Blok #63502522`) canlıya alındı ve doğrulandı
- [x] Uniswap v3 Full Range `%1` likidite havuzu (`LP #6699964`) + `notchprotocol.org` HTTPS yayını
- [x] Canlı GitHub OAuth EIP-712 self-claim servisi (`api.notchprotocol.org`) + saf logo README SVG rozetleri
- [x] Apple Liquid Glass arayüz + yerel EIP-6963 Base cüzdan bağlantısı (`v1.1.0`)
- [x] Açık kaynak 0 TL X geliştirici radarı ve büyüme motoru ([`haydarsahin0/notch-x-algorithm`](https://github.com/haydarsahin0/notch-x-algorithm))
- [ ] İlk 50 bağımsız GitHub geliştiricisinin (`5–100 ★`, en büyük reposu `< 1.000 ★`) ödüllendirilmesi ve rozetlenmesi
- [ ] Topluluk tarafından tetiklenecek ilk `NotchFeeSplitter` %15 kalıcı zincir üstü yakım işlemi

## Yıldız Geçmişi (Star History)

<a href="https://star-history.com/#haydarsahin0/notch&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="web/star-history-dark.svg" />
   <source media="(prefers-color-scheme: light)" srcset="web/star-history-light.svg" />
   <img alt="haydarsahin0/notch Star History Chart — 5 Stars" src="web/star-history-dark.svg" width="100%" />
 </picture>
</a>

---

<p align="center">
  <b>Üret. Doğrula. Base'de Yayınla.</b><br/>
  <sub><a href="LICENSE">MIT Lisansı</a> altında açık kaynak olarak sunulmuştur.</sub>
</p>
