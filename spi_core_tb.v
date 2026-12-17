`define SPI_APB_DATA_WIDTH 8
`define SPI_REG_WIDTH 8
`define SPI_APB_ADDR_WIDTH 3

module spi_core_tb();
    reg PCLK = 1'b0;
    reg PRESET_n;
    reg [`SPI_APB_ADDR_WIDTH-1:0] PADDR;
    reg PWRITE;
    reg PSEL;
    reg PENABLE;
    reg [`SPI_APB_DATA_WIDTH-1:0] PWDATA;
    wire [`SPI_APB_DATA_WIDTH-1:0] PRDATA;
    wire PREADY;
    wire PSLVERR;
    reg miso;
    wire ss;
    wire sclk;
    wire spi_interrupt_request;
    wire mosi;
    integer i;
	 // Instantiation of SPI Core DUT
spi_core SPI_CORE(
    .PCLK(PCLK),
    .PRESET_n(PRESET_n),
    .PADDR_i(PADDR),
    .PWRITE_i(PWRITE),
    .PSEL_i(PSEL),
    .PENABLE_i(PENABLE),
    .PWDATA_i(PWDATA),
    .PRDATA_o(PRDATA),
    .PREADY_o(PREADY),
    .PSLVERR_o(PSLVERR),
    .miso_i(miso),
    .ss_o(ss),
    .sclk_o(sclk),
    .spi_interrupt_request_o(spi_interrupt_request),
    .mosi_o(mosi)
);

// Clock Generation
always #5 PCLK = ~PCLK;
// Resets the SPI Core Module
task reset;
    begin
        @(posedge PCLK)
        PRESET_n = 1'b0;
        @(posedge PCLK)
        PRESET_n = 1'b1;
    end
endtask
// APB Protocol
// Setting the Control Registers (CR1 and CR2) and Baud Rate Register
task write_registers(input [7:0] contrl_data, input [7:0] contr2_data, input [7:0] baud_data);
    begin
        @(posedge PCLK)
        PADDR   = 3'b0; // Control Register 1
        PWRITE  = 1'b1;
        PSEL    = 1'b1;
        PENABLE = 1'b0;
        PWDATA  = contrl_data;

        @(posedge PCLK) // Control Register 1
        PADDR   = 3'b0;
        PWRITE  = 1'b1;
        PSEL    = 1'b1;
        PENABLE = 1'b1;
        PWDATA  = contrl_data;

        @(posedge PCLK)
        wait(PREADY);
        PENABLE = 1'b0;

        @(posedge PCLK)
        PADDR   = 3'b1; // Control register 2
        PWRITE  = 1'b1;
        PSEL    = 1'b1;
        PENABLE = 1'b1;
        PWDATA  = contr2_data;

        @(posedge PCLK)
        wait(PREADY);
        PENABLE = 1'b0;

        @(posedge PCLK)
        PADDR   = 3'b010; // Baud Rate Register
        PWRITE  = 1'b1;
        PSEL    = 1'b1;
        PENABLE = 1'b1;
        PWDATA  = baud_data;

        @(posedge PCLK)
        wait(PREADY);
        PENABLE = 1'b0;
    end
endtask
// Write the Value to the Data Register
task write_data_register(input [7:0] write_data);
    begin

        @(posedge PCLK)
        PADDR   = 3'b101;
        PWRITE  = 1'b1;
        PSEL    = 1'b1;
        PENABLE = 1'b1;
        PWDATA  = write_data;

        @(posedge PCLK)
        PADDR   = 3'b101;
        PWRITE  = 1'b1;
        PSEL    = 1'b1;
        PENABLE = 1'b1;
        PWDATA  = write_data;

        @(posedge PCLK)
        wait(PREADY);
        PADDR   = 3'b101;
        PWRITE  = 1'b0;
        PSEL    = 1'b0;
        PENABLE = 1'b0;
        PWDATA  = write_data;

    end
endtask
task write_d_register(input[3:0]address, input[7:0]data);
    begin
        @(negedge PCLK)
        PADDR   = address;
        PWRITE  = 1'b1;
        PSEL    = 1'b1;
        PENABLE = 1'b1;
        PWDATA  = data;

        @(negedge PCLK)
        PADDR   = address;
        PWRITE  = 1'b1;
        PSEL    = 1'b1;
        PENABLE = 1'b1;
        PWDATA  = data;

        @(negedge PCLK)
        wait(PREADY);
        PADDR   = address;
        PWRITE  = 1'b0;
        PSEL    = 1'b0;
        PENABLE = 1'b0;
        PWDATA  = data;
    end
endtask


task write_d_register1(input[3:0]address, input[7:0]data);
    begin
        @(negedge PCLK)
        PADDR   = address;
        PWRITE  = 1'b1;
        PSEL    = 1'b1;
        PENABLE = 1'b0;
        PWDATA  = data;

        @(negedge PCLK)
        PADDR   = address;
        PWRITE  = 1'b1;
        PSEL    = 1'b0;
        PENABLE = 1'b0;
        PWDATA  = data;

        @(negedge PCLK)
        @(negedge PCLK)
        wait(PREADY);
        PADDR   = address;
        PWRITE  = 1'b0;
        PSEL    = 1'b0;
        PENABLE = 1'b0;
        PWDATA  = data;
    end
endtask


// Write the Miso Data through the MISO ports clk low to high shifting from index 0
task write_miso_data_low_lsbfe(input [7:0] miso_data);
    begin
        wait(~ss);
        miso = miso_data[0];
        @(negedge sclk);
        for(i=1; i<=7; i=i+1)
        begin
            @(negedge sclk)
            miso = miso_data[i];
        end
    end
endtask


// Write the Miso Data through the MISO port
task write_miso_data_low_lsbfe0(input [7:0] miso_data);
    begin
        wait(~ss);
        for(i=7; i>=0; i=i-1)
        begin
            @(negedge sclk)
            miso = miso_data[i];
        end
    end
endtask


// Write the Miso Data through the MISO port sclk high to low shifting from index 0
task write_miso_data_high_lsbfe(input [7:0] miso_data);
    begin
        miso = 0;
        wait(~ss);
        for(i=0; i<=7; i=i+1)
        begin
            @(posedge sclk)
            miso=miso_data[i];
        end
    end
endtask


// Write the Miso Data through the MISO port sclk high to low shifting from index 0
task write_miso_data_high_lsbfe0(input [7:0] miso_data);
    begin
        wait(~ss);
        miso = miso_data[7];
        for(i=6; i>=0; i=i-1)
        begin
            @(posedge sclk)
            miso=miso_data[i];
        end
    end
endtask


// Reading the Data from the Control Register, Baud Rate Register,
// Status Register and Data Register
task read_data;
    begin
        @(negedge PCLK)
        PADDR   = 3'b0;
        PWRITE  = 1'b0;
        PSEL    = 1'b1;
        PENABLE = 1'b0;

        @(negedge PCLK)
        PADDR   = 3'b0; // Control Register1
        PWRITE  = 1'b0;
        PSEL    = 1'b1;
        PENABLE = 1'b1;

        @(negedge PCLK)
        wait(PREADY);
        PENABLE = 1'b0;

        @(negedge PCLK)
        PADDR   = 3'b1; // Control Register 2
        PWRITE  = 1'b0;
        PSEL    = 1'b1;
        PENABLE = 1'b1;

        @(negedge PCLK)
        wait(PREADY);
        PENABLE = 1'b0;

        @(negedge PCLK)
        PADDR   = 3'b010; // Baud Rate Register
        PWRITE  = 1'b0;
        PSEL    = 1'b1;
        PENABLE = 1'b1;

        @(negedge PCLK)
        wait(PREADY);
        PENABLE = 1'b0;

        @(negedge PCLK)
        PADDR   = 3'b011; // Status Register
        PWRITE  = 1'b0;
        PSEL    = 1'b1;
        PENABLE = 1'b1;

        @(negedge PCLK)
        wait(PREADY);
        PENABLE = 1'b0;

        @(negedge PCLK)
        PADDR   = 3'b101; // Data Registers
        PWRITE  = 1'b0;
        PSEL    = 1'b1;
        PENABLE = 1'b1;

        @(negedge PCLK)
        wait(PREADY);
        PADDR   = 3'b101;
        PWRITE  = 1'b0;
        PSEL    = 1'b0;
        PENABLE = 1'b0;
    end
endtask


initial
    begin
        miso = 1'b0;
        reset;

        // Write Control Register with Cphase 1(even edges), Cpol0, lsbfe 1-checked
        write_registers(8'b1111_0111, 8'b0000_0000, 8'b0000_0011);
        write_data_register(8'b1010_1010);
        //write_miso_data_high_lsbfe(8'b0101_0101);
        write_miso_data_low_lsbfe(8'b01010111);
        #100;

        write_registers(8'b1111_0111, 8'b0000_0000, 8'b0000_0010);
        write_data_register(8'b1010_1010);
        //write_miso_data_high_lsbfe(8'b0101_0101);
        write_miso_data_low_lsbfe(8'b01010101);

        // // Write Control Register with Cphase 1(even edges), Cpol1, lsbfe 1-checked
        // write_registers(8'b1111_1101, 8'b1100_0001, 8'b0000_0010);
        // write_data_register(8'b0101_0101);
        // write_miso_data_high_lsbfe(8'b0101_0101);
        // #100;
		  #500 $finish;
    end

endmodule