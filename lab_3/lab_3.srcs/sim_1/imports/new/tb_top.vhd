----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/21/2026 02:23:37 PM
-- Design Name: 
-- Module Name: tb_top - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.all;

use STD.textio.all;
use std.env.finish;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity tb_top is
    generic(
        G_BIN_THRES : integer := 170
        
    );
--  Port ( );
end tb_top;

architecture Behavioral of tb_top is


component edge_det 
    Port ( i_bin_thres : in STD_LOGIC_VECTOR (7 downto 0);
           i_video : in STD_LOGIC_VECTOR (7 downto 0);
           clk : in STD_LOGIC;
           i_bin_en : in STD_LOGIC;
           i_fval : in STD_LOGIC;
           i_lval : in STD_LOGIC;
           rst : in STD_LOGIC;
           o_video : out STD_LOGIC_VECTOR (7 downto 0);
           o_fval : out STD_LOGIC;
           o_lval : out STD_LOGIC);
           
end component;
           
           
        
--type TEXT is file of STRING;
--type LINE is access STRING;

signal tb_clk :std_logic := '1';
signal tb_i_video: std_logic_vector(7 downto 0);
--signal pic_data : std_logic_vector(;
signal tb_bin_thres : STD_LOGIC_VECTOR (7 downto 0);
signal tb_bin_en :  STD_LOGIC;
signal tb_rst : std_logic;
signal tb_i_fval :  STD_LOGIC;
signal tb_i_lval : STD_LOGIC;
signal tb_i_fval_intern :  STD_LOGIC;
signal tb_i_lval_intern : STD_LOGIC ;
signal tb_o_video :STD_LOGIC_VECTOR(7 downto 0);
signal tb_o_fval : STD_LOGIC;
signal tb_o_lval : STD_LOGIC;
shared variable value : integer;
shared variable height : integer;
shared variable width: integer;
shared variable bit_width : integer;

begin
    uut: edge_det port map(
       i_bin_thres => tb_bin_thres,
       i_bin_en => tb_bin_en ,
       i_video => tb_i_video,
       rst => tb_rst,
       clk  => tb_clk ,
       i_fval  => tb_i_fval,
       i_lval => tb_i_lval,
       o_video => tb_o_video,
       o_fval => tb_o_fval,
       o_lval => tb_o_lval
    );
    
tb_bin_thres <= STD_LOGIC_VECTOR(to_unsigned(G_BIN_THRES,8));
tb_bin_en <= '0';

P_CLK : process
begin
    tb_clk <= not tb_clk;
    wait for 5 ns;
end process;



tb_i_fval  <= tb_i_fval_intern;
tb_i_lval <= tb_i_lval_intern;




P_INPUT_FILE : process
    file input_file : TEXT open read_mode is "C:\Users\lagah\Documents\Studium\Semester_6\lena_sw.txt" ; -- maybe another ..\ needed
    file input_file_2 : TEXT open read_mode is "C:\Users\lagah\Documents\Studium\Semester_6\tools.txt";
    variable inline : LINE;

    
    variable is_first_line : boolean := true;
begin
    report(boolean'image(endfile(input_file))); 
    while not (endfile(input_file)) loop
        
        
        readline(input_file, inline);
        if is_first_line then 
            read(inline, width);
            report ("Picture DATA: "& integer'image(width));
            read(inline, height );
            report ("Picture DATA: "& integer'image(height));
            read(inline, bit_width);
            report ("Picture DATA: "& integer'image(bit_width));
            is_first_line := false;
        else 
            
            for x in 1 to width loop
                wait until rising_edge(tb_clk);
                tb_i_fval_intern <= '1';
                tb_i_lval_intern <= '1';
                read(inline, value);
                tb_i_video <= std_logic_vector(TO_UNSIGNED(value,8));
            end loop;
            tb_i_lval_intern <= '0';
            if endfile(input_file) then 
                tb_i_fval_intern <= '0';
                exit;
            end if;
            wait for 200 ns;


        end if;
    end loop;
    
    
    report("end of imput file");
    wait for 20 us;
    
    tb_rst <= '1' ;
    tb_rst <= '0' after 1 us;

    report(boolean'image(endfile(input_file_2))); 
    while not (endfile(input_file_2)) loop
        
        
        readline(input_file_2, inline);
        if is_first_line then 
            read(inline, width);
            report ("Picture DATA: "& integer'image(width));
            read(inline, height );
            report ("Picture DATA: "& integer'image(height));
            read(inline, bit_width);
            report ("Picture DATA: "& integer'image(bit_width));
            is_first_line := false;
        else 
            
            for x in 1 to width loop
                wait until rising_edge(tb_clk);
                tb_i_fval_intern <= '1';
                tb_i_lval_intern <= '1';
                read(inline, value);
                tb_i_video <= std_logic_vector(TO_UNSIGNED(value,8));
            end loop;
            tb_i_lval_intern <= '0';
            if endfile(input_file_2) then 
                tb_i_fval_intern <= '0';
                exit;
            end if;
            wait for 200 ns;

            
        end if;
    end loop;
    report("end of imput file");
    wait;
    
end process;
P_OUTPUT_FILE: process
file output_file : TEXT open write_mode is "C:\Users\lagah\Documents\Studium\Semester_6\lena_sw_new.txt" ;
file output_file_2 : TEXT open write_mode is "C:\Users\lagah\Documents\Studium\Semester_6\tools_new.txt" ;    

--variable inline : LINE;
    --variable value : integer;
    variable buf: LINE;
    variable is_first_line : boolean := true;
    variable tb_o_lval_ff: std_logic;
begin 
     
    wait until tb_o_fval = '1';
    
    write(buf, width);
    write(buf, string'(" "));
    write(buf, height);
    write(buf, string'(" "));
    write(buf, bit_width);
    writeline(output_file, buf);
    
    while tb_o_fval = '1' loop
        wait until rising_edge(tb_clk);
        
        if tb_o_lval = '1' then
            --report("o_lval = 1");
            write(buf, TO_INTEGER(unsigned(tb_o_video)));
            write(buf, string'(" "));
        elsif tb_o_lval_ff = '1' and tb_o_lval = '0' then
            --report("o_lval = 0");
            writeline(output_file, buf);
        end if;
        
        tb_o_lval_ff := tb_o_lval;


          
    end loop;
    report("end of simulation can stop it now");  
    

    wait until tb_o_fval = '1';
    
    write(buf, width);
    write(buf, string'(" "));
    write(buf, height);
    write(buf, string'(" "));
    write(buf, bit_width);
    writeline(output_file_2, buf);
    
    while tb_o_fval = '1' loop
        wait until rising_edge(tb_clk);
        
        if tb_o_lval = '1' then
            --report("o_lval = 1");
            write(buf, TO_INTEGER(unsigned(tb_o_video)));
            write(buf, string'(" "));
        elsif tb_o_lval_ff = '1' and tb_o_lval = '0' then
            --report("o_lval = 0");
            writeline(output_file_2, buf);
        end if;
        
        tb_o_lval_ff := tb_o_lval;


          
    end loop;
    report("end of simulation can stop it now");  
    

end process;
end Behavioral;
