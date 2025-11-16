

// based on https://github.com/arghunter/SuperMic.git

module delay_module (
  input wire clk,
  input wire rst,
  input wire [2:0] delay_select,
  input wire [15:0] pcm_data_0,
  input wire [15:0] pcm_data_1,
  input wire [15:0] pcm_data_2,
  output wire [15:0] delayed_pcm_data_0,
  output wire [15:0] delayed_pcm_data_1,
  output wire [15:0] delayed_pcm_data_2
);

    wire [15:0] pcm_data [2:0];
    wire [15:0] delayed_pcm_data [2:0];
    reg [3:0] mic_delays [2:0];

    integer x;
    initial begin
      for (x = 0; x < 3; x = x + 1) begin
        mic_delays[x] = 0;
       end
    end

    assign pcm_data[0] = pcm_data_0;
    assign pcm_data[1] = pcm_data_1;
    assign pcm_data[2] = pcm_data_2;

    assign delayed_pcmdata_0 = delayed_pcm_data[0];
    assign delayed_pcm_data_1 = delayed_pcm_data[1];
    assign delayed_pcm_data_2 = delayed_pcm_data[2];

    always @(delay_select) begin
        case (delay_select)
          // M33 as source
          0 : begin
                mic_delays[0] = 0;  // M31
                mic_delays[1] = 1;  // M14
                mic_delays[2] = 3;  // M28
            end
          // M14 as source
          1 : begin
                mic_delays[0] = 1;  // M31
                mic_delays[1] = 0;  // M14
                mic_delays[2] = 1;  // M28
            end
          // M28 as source
          2 : begin
                mic_delays[0] = 3;  // M31
                mic_delays[1] = 1;  // M14
                mic_delays[2] = 0;  // M28
            end
          default : begin
                mic_delays[0] = 0;
                mic_delays[1] = 0;
                mic_delays[2] = 0;
            end
    endcase
    end

    genvar j;

    generate
      for (j = 0; j < 3; j = j + 1) begin : delay_line_gen
      delay_line u_delay_line (
        .clk(clk),
        .rst(rst),
        .delay(mic_delays[j]),
        .pcm_data(pcm_data[j]),
        .delayed_pcm_data(delayed_pcm_data[j])
      );
      end
    endgenerate

endmodule
