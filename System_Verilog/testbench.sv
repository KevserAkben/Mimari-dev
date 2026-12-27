module testbench;
    logic saat, temizle;

    riscv_single_cycle islemci (.saat(saat), .temizle(temizle));

    always #5 saat = ~saat;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);

        saat = 0;
        temizle = 1;
        #12 temizle = 0;
        #80;

        $display("x1=%0d x2=%0d x3=%0d x4=%0d",
                 islemci.yazmac_birimi.kaydediciler[1], islemci.yazmac_birimi.kaydediciler[2],
                 islemci.yazmac_birimi.kaydediciler[3], islemci.yazmac_birimi.kaydediciler[4]);
        $display("x5=%0d x6=%0d x7=%0d RAM[4]=%0d",
                 islemci.yazmac_birimi.kaydediciler[5], islemci.yazmac_birimi.kaydediciler[6],
                 islemci.yazmac_birimi.kaydediciler[7], islemci.veri_birimi.veri_deposu[1]);

        if (islemci.yazmac_birimi.kaydediciler[1] === 32'd10 &&
            islemci.yazmac_birimi.kaydediciler[2] === 32'd6  &&
            islemci.yazmac_birimi.kaydediciler[3] === 32'd16 &&
            islemci.yazmac_birimi.kaydediciler[4] === 32'd4  &&
            islemci.yazmac_birimi.kaydediciler[5] === 32'd16 &&
            islemci.yazmac_birimi.kaydediciler[6] === 32'd0  &&
            islemci.yazmac_birimi.kaydediciler[7] === 32'd20 &&
            islemci.veri_birimi.veri_deposu[1] === 32'd16)
            $display("TEST BASARILI");
        else
            $display("TEST HATALI");

        $finish;
    end
endmodule
