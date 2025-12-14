# Kółko i Krzyżyk na Sui

![Sui TTT Logo](suiTTTlogo.png)

Implementacja gry Kółko i Krzyżyk na blockchainie Sui z wykorzystaniem smart kontraktów Move.

## Funkcje

- Gra kółko i krzyżyk dla dwóch graczy
- Dwie wersje: współdzielona (shared) i scentralizowana (owned)
- System trofeów NFT dla zwycięzców
- Kompletne testy

## Użycie

### Budowanie i testowanie

```bash
cd move
sui move build
sui move test
```

### Wdrożenie

```bash
# Wdróż na testnet
sui client publish --gas-budget 50000000

# Lub użyj skryptu
./scripts/deploy.sh
```

### Gra (wersja współdzielona)

```bash
# Utwórz nową grę
sui client call \
  --package $PACKAGE_ID \
  --module shared \
  --function new \
  --args <gracz1> <gracz2> \
  --gas-budget 10000000

# Wykonaj ruch (wiersz 0-2, kolumna 0-2)
sui client call \
  --package $PACKAGE_ID \
  --module shared \
  --function place_mark \
  --args <id_gry> <wiersz> <kolumna> \
  --gas-budget 10000000
```

## Struktura

- `sources/common.move` - wspólne funkcje i logika gry
- `sources/shared.move` - wersja współdzielona (zalecana)
- `sources/owned.move` - wersja scentralizowana
- `scripts/` - skrypty do wdrażania i przykłady