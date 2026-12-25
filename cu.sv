/*
    Copyright Nam_exx00 All Rights Reserved

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Unless required by applicable law or agreed to in writing, software
    distributed under the License is distributed on an "AS IS" BASIS,
    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
    See the License for the specific language governing permissions and
    limitations under the License.
*/

module NTI1225_A1X#(
    parameter init = 0,
    parameter vendor = 0, // (0 = unk)
    parameter model = 0, // (0 = unk)
    parameter std = 0, // (0 = unk)
    parameter cnt = 8 // (0 = unk)
)(
    // Basic
    input clock, reset,

    // Memory
    output reg req,
    input ack,
    output reg mode, // (0 = Read; 1 = Write)
    output reg wid, // (0 = 8-Bit; 1 = 16-Bit; 2 = 32-Bit)
    output reg [31:0] addr,
    input [31:0] rd,
    output reg [31:0] wd,

    // System
    output reg trig,
    input done,
    input reg [31:0] dat,

    // Global Registers
    output reg [31:0] val,
    output reg [31:0] prm,
    output reg [cnt-1:0][31:0] tmp
);

    // System Registers
    reg exec;
    reg [7:0] inst;

    always @(posedge clock or negedge reset)
        if (reset) if (exec) case (inst[1:0])
            2'b00: begin // lim
                val <= inst[7:2];
                exec <= 0;
            end
            2'b01: begin // aim
                val <= val + inst[7:2];
                exec <= 0;
            end
            2'b10: begin // bim
                val <= val << inst[7:2];
                exec <= 0;
            end
            2'b11: case (inst[7:2])
                8'h00: begin // mov
                    prm <= val;
                    exec <= 0;
                end
                8'h01: begin // set
                    tmp[prm] <= val;
                    exec <= 0;
                end
                8'h02: begin // get
                    val <= tmp[prm];
                    exec <= 0;
                end
                8'h03: begin // add
                    val <= val + prm;
                    exec <= 0;
                end
                8'h04: begin // sub
                    val <= val - prm;
                    exec <= 0;
                end
                8'h05: begin // and
                    val <= val & prm;
                    exec <= 0;
                end
                8'h06: begin // or
                    val <= val | prm;
                    exec <= 0;
                end
                8'h07: begin // eor
                    val <= val ^ prm;
                    exec <= 0;
                end
                8'h08: begin // lsf
                    val <= val << prm;
                    exec <= 0;
                end
                8'h09: begin // rsf
                    val <= val >> prm;
                    exec <= 0;
                end
                8'h0A: begin // ars
                    val <= $signed(val) >> prm;
                    exec <= 0;
                end
                8'h0B: begin // ne
                    val <= (val != prm) ? 1 : 0;
                    exec <= 0;
                end
                8'h0C: begin // lt
                    val <= (val < prm) ? 1 : 0;
                    exec <= 0;
                end
                8'h0D: begin // slt
                    val <= ($signed(val) < $signed(prm)) ? 1 : 0;
                    exec <= 0;
                end
                8'h0E: begin // cnd
                    tmp[0] <= val ? prm : tmp[0];
                    exec <= 0;
                end
                8'h0F: if (req && ack) begin // ld
                    val <= rd;
                    req <= 0;
                    exec <= 0;
                end else begin
                    mode <= 0; // Read
                    wid <= 0;
                    addr <= val;
                    req <= 1;
                end
                8'h10: if (req && ack) begin // str
                    req <= 0;
                    exec <= 0;
                end else begin
                    mode <= 1; // Write
                    wid <= 0;
                    addr <= val;
                    wd <= prm;
                    req <= 1;
                end
                8'h11: if (req && ack) begin // lds
                    val <= rd;
                    req <= 0;
                    exec <= 0;
                end else begin
                    mode <= 0; // Read
                    wid <= 1;
                    addr <= val;
                    req <= 1;
                end
                8'h12: if (req && ack) begin // strs
                    req <= 0;
                    exec <= 0;
                end else begin
                    mode <= 1; // Write
                    wid <= 1;
                    addr <= val;
                    wd <= prm;
                    req <= 1;
                end
                8'h13: begin // inf
                    case (val)
                        default: val <= 0; // unk
                        16'h0000: val <= vendor; // vdr
                        16'h0001: val <= model; // mdl
                        16'h0002: val <= std; // std
                        16'h0003: val <= 2; // fmt (0 = unk; 2 = NTI1225_A1X)
                        16'h0004: val <= cnt; // cnt (0 = unk)
                        16'h0005: val <= 1; // wrd
                    endcase
                    exec <= 0;
                end
                8'h14: if (trig && done) begin // sys
                    val <= dat;
                    trig <= 0;
                    exec <= 0;
                end else trig <= 1;
                8'h15: if (req && ack) begin // ldw
                    val <= rd;
                    req <= 0;
                    exec <= 0;
                end else begin
                    mode <= 0; // Read
                    wid <= 2; // 32-Bit
                    addr <= val;
                    req <= 1;
                end
                8'h16: if (req && ack) begin // strw
                    req <= 0;
                    exec <= 0;
                end else begin
                    mode <= 1; // Write
                    wid <= 2; // 32-Bit
                    addr <= val;
                    wd <= prm;
                    req <= 1;
                end
                default: exec <= 0;
            endcase
        endcase else if (req && ack) begin
            inst <= rd;
            tmp[0] <= tmp[0] + 1;
            req <= 0;
            exec <= 1;
        end else begin
            mode <= 0; // Read
            wid <= 0;
            addr <= tmp[0];
            req <= 1;
        end else begin
            tmp[0] <= init;
            req <= 0;
            exec <= 0;
        end
endmodule