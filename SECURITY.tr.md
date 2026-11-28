[English](SECURITY.md) · **Türkçe** · [简体中文](SECURITY.zh-CN.md)

# Güvenlik Politikası

## Kapsam

[`contracts/src/`](contracts/src/) altındaki tüm akıllı kontratlar açık kaynaktır, deploy edildikten sonra değiştirilemez ve denetlenmiş OpenZeppelin Contracts v5.1.0 üzerine kurulmuştur:

- `NotchToken.sol` — Sabit 10M ERC-20 (`ERC20`, `ERC20Permit`, `ERC20Burnable`), ek basım yok, %0 transfer vergisi.
- `BuilderGiftVault.sol` — `Ownable2Step`, `Pausable`, `ReentrancyGuard`, EIP-712 imza doğrulaması, günlük çıkış tavanı, kurucu/doğrulayıcı self-transfer koruması.
- `LiquidityTrancheVault.sol` — `Ownable2Step`, `ReentrancyGuard`, 30 gün bekleme süresi, zorunlu 48 saat açık zaman kilidi.
- `NotchFeeSplitter.sol` — `Ownable2Step`, `ReentrancyGuard`, herkesin tetikleyebildiği %15 kalıcı yakım / %85 ücret paylaşımı.
- `FounderVesting.sol` — OpenZeppelin `VestingWallet` (365 günlük doğrusal hak ediş).

## Güvenlik Açığı Bildirimi

Henüz giderilmemiş bir güvenlik açığı için lütfen **herkese açık GitHub Issue açmayın**.
Bunun yerine bu reponun gizli güvenlik bildirimi (Private Vulnerability Reporting) sekmesini kullanın veya doğrudan `@haydarsahin0` ile şu bilgilerle iletişime geçin:

- Etkilenen kontrat ve fonksiyon
- Sorunu yeniden üreten minimal bir Foundry kanıt testi (PoC)
- Önerilen çözüm / azaltım yöntemi
