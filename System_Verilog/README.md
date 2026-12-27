# 32-Bit RISC-V Tek Çevrimli İşlemci

EDA Playground bağlantısı: https://edaplayground.com/x/jEFL

# RV32I Tek Cevrimli Islemci ve Haftalik Devrelerin Birlesimi

Bu klasor donem sonu ödevi RV32I haftalik SystemVerilog calismalarindaki devre yaklasimlariyla birlestirir.

## Dosyalar

- `design.sv`: Islemci, yardimci devreler ve 4 bit carpici.
- `testbench.sv`: Islemci sonuc kontrolleri ve carpici icin tum 16x16 giris kombinasyonlarini test eder.
- `program.mem`: 9 komutluk dogrulama programi.

## Calistirma

EDA Playground'da SystemVerilog secin. `design.sv` dosyasini Design alanina, `testbench.sv` dosyasini Testbench alanina, `program.mem` dosyasini da calisma dosyalarina ekleyin. Simulasyonu calistirin. Basarili testte su mesaj gorunur:

`TEST BASARILI`


