module tam_toplayici (
    input  logic bit1, bit2, elde_giris,
    output logic toplam, elde_cikis
);
    
    assign toplam = bit1 ^ bit2 ^ elde_giris;
   
   assign elde_cikis = (bit1 & bit2 ) | (bit1 & elde_giris) | (bit2 & elde_giris);
endmodule


module toplayici_cikarici_32bit (
    input  logic [31:0] deger1, deger2,
    input  logic        cikarma_mi,
    output logic [31:0] netice,
    output logic        son_elde
);
    logic [31:0] deger2_secilen;
    logic [32:0] elde;

    
    assign deger2_secilen = deger2 ^ {32{cikarma_mi}};
    assign elde[0] = cikarma_mi;

  
    for (genvar basamak = 0; basamak < 32; basamak++) begin : zincir
        tam_toplayici hucre (
            .bit1(deger1[basamak]), .bit2(deger2_secilen[basamak]), .elde_giris(elde[basamak]),
            .toplam(netice[basamak]), .elde_cikis(elde[basamak+1])
        );
    end

    assign son_elde = elde[32];
endmodule

module program_counter (
    input  logic        saat, temizle, dal_secimi,
    input  logic [31:0] sabit_sayi,
    output logic [31:0] sayac
);
    logic [31:0] artis_miktari, sonraki_sayac;

   
    assign artis_miktari = dal_secimi ? sabit_sayi : 32'd4;

    toplayici_cikarici_32bit sayac_toplayici (
        .deger1(sayac), .deger2(artis_miktari), .cikarma_mi(1'b0),
        .netice(sonraki_sayac), .son_elde()
    );

    always_ff @(posedge saat or posedge temizle) begin
        if (temizle) sayac <= 32'd0;
        else         sayac <= sonraki_sayac;
    end
endmodule

module komut_bellegi (
    input  logic [31:0] konum,
    output logic [31:0] buyruk
);
    logic [31:0] buyruk_deposu [0:255];

    initial $readmemh("program.mem", buyruk_deposu);

    assign buyruk = buyruk_deposu[konum[9:2]];
endmodule

module yazmac_obegi (
    input  logic        saat, temizle, kaydedici_yazma_izni,
    input  logic [4:0]  kaynak_no1, kaynak_no2, hedef_no,
    input  logic [31:0] yazilacak_veri,
    output logic [31:0] kaynak_deger1, kaynak_deger2
);
    logic [31:0] kaydediciler [0:31];

    always_ff @(posedge saat or posedge temizle) begin
        if (temizle) begin
            for (int indis = 0; indis < 32; indis++) kaydediciler[indis] <= 32'd0;
        end else if (kaydedici_yazma_izni && hedef_no != 5'd0) begin
            kaydediciler[hedef_no] <= yazilacak_veri;
        end
    end

    assign kaynak_deger1 = (kaynak_no1 == 5'd0) ? 32'd0 : kaydediciler[kaynak_no1];
    assign kaynak_deger2 = (kaynak_no2 == 5'd0) ? 32'd0 : kaydediciler[kaynak_no2];
endmodule

module anlik_uretici (
    input  logic [31:0] buyruk,
    output logic [31:0] sabit_sayi
);
    logic [31:0] sabit_i, sabit_s, sabit_b;

    assign sabit_i = {{20{buyruk[31]}}, buyruk[31:20]};
    assign sabit_s = {{20{buyruk[31]}}, buyruk[31:25], buyruk[11:7]};
    assign sabit_b = {{19{buyruk[31]}}, buyruk[31], buyruk[7], buyruk[30:25], buyruk[11:8], 1'b0};

    assign sabit_sayi = (buyruk[6:0] == 7'b0100011) ? sabit_s :
                     (buyruk[6:0] == 7'b1100011) ? sabit_b : sabit_i;
endmodule

module kontrol_birimi (
    input  logic [6:0] islem_kodu,
    input  logic [2:0] islev3,
    input  logic       islev7_biti,
    output logic       kaydedici_yazma_izni, ikinci_giris_secimi, hafiza_okuma_izni, hafiza_yazma_izni, hafizadan_al, atlama_buyrugu,
    output logic [2:0] islem_secimi
);
    always_comb begin
        kaydedici_yazma_izni   = 1'b0;
        ikinci_giris_secimi     = 1'b0;
        hafiza_okuma_izni    = 1'b0;
        hafiza_yazma_izni   = 1'b0;
        hafizadan_al  = 1'b0;
        atlama_buyrugu      = 1'b0;
        islem_secimi = 3'b000;

        case (islem_kodu)
            7'b0110011: begin
                kaydedici_yazma_izni = 1'b1;
                case (islev3)
                    3'b000:  islem_secimi = islev7_biti ? 3'b001 : 3'b000;
                    3'b111:  islem_secimi = 3'b010;
                    3'b110:  islem_secimi = 3'b011;
                    default: kaydedici_yazma_izni   = 1'b0;
                endcase
            end
            7'b0010011: begin
                kaydedici_yazma_izni = 1'b1;
                ikinci_giris_secimi   = 1'b1;
            end
            7'b0000011: begin
                kaydedici_yazma_izni  = 1'b1;
                ikinci_giris_secimi    = 1'b1;
                hafiza_okuma_izni   = 1'b1;
                hafizadan_al = 1'b1;
            end
            7'b0100011: begin
                ikinci_giris_secimi   = 1'b1;
                hafiza_yazma_izni = 1'b1;
            end
            7'b1100011: begin
                atlama_buyrugu      = 1'b1;
                islem_secimi = 3'b001;
            end
            default: ;
        endcase
    end
endmodule

module alu_32bit (
    input  logic [31:0] sayi1, sayi2,
    input  logic [2:0]  islem_secimi, 
    output logic [31:0] cikti,
    output logic        cikti_sifir_mi
);
    logic [31:0] toplama_cikarma_neticesi, ve_neticesi, veya_neticesi;


    toplayici_cikarici_32bit aritmetik_birim (
        .deger1(sayi1), .deger2(sayi2), .cikarma_mi(islem_secimi[0]),
        .netice(toplama_cikarma_neticesi), .son_elde()
    );

   
    assign ve_neticesi   = sayi1 & sayi2;
    assign veya_neticesi = sayi1 | sayi2;

    
    always_comb begin
        case (islem_secimi)
            3'b000:  cikti = toplama_cikarma_neticesi;
            3'b001:  cikti = toplama_cikarma_neticesi;
            3'b010:  cikti = ve_neticesi;
            3'b011:  cikti = veya_neticesi;
            default: cikti = 32'd0;
        endcase
    end

    assign cikti_sifir_mi = (cikti == 32'd0);
endmodule

module veri_bellegi (
    input  logic        saat, hafiza_okuma_izni, hafiza_yazma_izni,
    input  logic [31:0] konum, yazilacak_veri,
    output logic [31:0] hafizadan_okunan
);
    logic [31:0] veri_deposu [0:255];

    always_ff @(posedge saat) begin
        if (hafiza_yazma_izni) veri_deposu[konum[9:2]] <= yazilacak_veri;
    end

    assign hafizadan_okunan = hafiza_okuma_izni ? veri_deposu[konum[9:2]] : 32'd0;
endmodule

module riscv_single_cycle (
    input logic saat, temizle
);
    logic [31:0] sayac, buyruk, sabit_sayi;
    logic [31:0] kaynak_deger1, kaynak_deger2, ikinci_sayi, hesap_sonucu;
    logic [31:0] hafiza_verisi, yazilacak_veri;
    logic        kaydedici_yazma_izni, ikinci_giris_secimi, hafiza_okuma_izni, hafiza_yazma_izni, hafizadan_al, atlama_buyrugu;
    logic        cikti_sifir_mi, dal_secimi;
    logic [2:0]  islem_secimi;

    assign dal_secimi           = atlama_buyrugu & cikti_sifir_mi;
    assign ikinci_sayi = ikinci_giris_secimi ? sabit_sayi : kaynak_deger2;
    assign yazilacak_veri   = hafizadan_al ? hafiza_verisi : hesap_sonucu;

    program_counter pc_birimi (
        .saat(saat), .temizle(temizle), .dal_secimi(dal_secimi),
        .sabit_sayi(sabit_sayi), .sayac(sayac)
    );

    komut_bellegi komut_birimi (
        .konum(sayac), .buyruk(buyruk)
    );

    yazmac_obegi yazmac_birimi (
        .saat(saat), .temizle(temizle), .kaydedici_yazma_izni(kaydedici_yazma_izni),
        .kaynak_no1(buyruk[19:15]), .kaynak_no2(buyruk[24:20]), .hedef_no(buyruk[11:7]),
        .yazilacak_veri(yazilacak_veri), .kaynak_deger1(kaynak_deger1), .kaynak_deger2(kaynak_deger2)
    );

    anlik_uretici anlik_birimi (
        .buyruk(buyruk), .sabit_sayi(sabit_sayi)
    );

    kontrol_birimi kontrol (
        .islem_kodu(buyruk[6:0]), .islev3(buyruk[14:12]), .islev7_biti(buyruk[30]),
        .kaydedici_yazma_izni(kaydedici_yazma_izni), .ikinci_giris_secimi(ikinci_giris_secimi), .hafiza_okuma_izni(hafiza_okuma_izni),
        .hafiza_yazma_izni(hafiza_yazma_izni), .hafizadan_al(hafizadan_al), .atlama_buyrugu(atlama_buyrugu),
        .islem_secimi(islem_secimi)
    );

    alu_32bit alu (
        .sayi1(kaynak_deger1), .sayi2(ikinci_sayi), .islem_secimi(islem_secimi),
        .cikti(hesap_sonucu), .cikti_sifir_mi(cikti_sifir_mi)
    );

    veri_bellegi veri_birimi (
        .saat(saat), .hafiza_okuma_izni(hafiza_okuma_izni), .hafiza_yazma_izni(hafiza_yazma_izni),
        .konum(hesap_sonucu), .yazilacak_veri(kaynak_deger2), .hafizadan_okunan(hafiza_verisi)
    );
endmodule
