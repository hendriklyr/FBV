----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/07/2026 07:08:16 PM
-- Design Name: 
-- Module Name: edge_det - Behavioral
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
use ieee.numeric_std.all;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity edge_det is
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
end edge_det;

architecture Behavioral of edge_det is

component fifo_generator_0
    port(
        clk     : in    STD_LOGIC;                
        srst    : in    STD_LOGIC;            
        full    : out   STD_LOGIC;
        din     : in    STD_LOGIC_VECTOR (7 downto 0);            
        wr_en   : in    STD_LOGIC;            
        rd_en   : in    STD_LOGIC;            
        empty   : out   STD_LOGIC;                
        dout    : out   STD_LOGIC_VECTOR (7 downto 0)
    );
end component ;

component fifo_generator_1
    port(
        clk     : in    STD_LOGIC;                
        srst    : in    STD_LOGIC;            
        full    : out   STD_LOGIC;
        din     : in    STD_LOGIC_VECTOR (7 downto 0);            
        wr_en   : in    STD_LOGIC;            
        rd_en   : in    STD_LOGIC;            
        empty   : out   STD_LOGIC;                
        dout    : out   STD_LOGIC_VECTOR (7 downto 0)
    );
end component ;

component cordic_0
    port(
        aclk     : in    STD_LOGIC;                
        s_axis_cartesian_tvalid : in    STD_LOGIC; -- shall be '1' all the time
        s_axis_cartesian_tdata  : in    STD_LOGIC_VECTOR (23 downto 0);            
        m_axis_dout_tdata       : out   STD_LOGIC_VECTOR (7 downto 0);
        m_axis_dout_tvalid      : out   STD_LOGIC
    );
end component ;
--signal to controll FIFO
signal II_rd_en , II_wr_en, I_rd_en, I_wr_en : STD_LOGIC := '0';
signal II_din, II_dout, I_din, I_dout : STD_LOGIC_VECTOR(7 downto 0);

--signal to delay rd enable of both FIFO's
signal is_first_line : STD_LOGIC := '1';
signal tmp_lval : std_logic ;

--signal to calc
signal I_dout_temp, I_dout_temp_temp : STD_LOGIC_VECTOR(7 downto 0);
signal I_diff_res, II_diff_res : signed(8 downto 0);
signal I_mul_res, II_mul_res : unsigned(17 downto 0);
signal add_res : unsigned(18 downto 0);

--signal to controll cordic
signal i_tvalid, o_tvalid : STD_LOGIC; -- TODO i_valid delay n cycles 
signal sqrt_in_data : STD_LOGIC_VECTOR(23 downto 0);
signal sqrt_out_data : STD_LOGIC_VECTOR(7 downto 0);

--signal to delay
signal sr_lval : STD_LOGIC_VECTOR(12 downto 0) := ((others => '0') );
signal sr_fval : STD_LOGIC_VECTOR(12 downto 0) := ((others => '0') );
-- halllo kack vivados
begin

    I_wr_en  <= i_lval and i_fval;
    II_wr_en <= i_lval and i_fval;

    I_din   <= i_video;
    II_din  <= I_dout;
    I_rd_en     <= i_fval and i_lval and not is_first_line ;
    II_rd_en    <= i_fval and i_lval and not is_first_line ; 

    sqrt_in_data <= "00000" & STD_LOGIC_VECTOR(add_res); 

    P_FILL_FIFO : process(clk)
    begin 
        if rising_edge(clk) then 
            
            tmp_lval <= i_lval;
            if tmp_lval = '1' and i_lval = '0' then 
                if (is_first_line = '1' ) then 
                    is_first_line <= '0'; -- muss an lval angepasst werden TODO
                elsif ( is_first_line = '0' ) then
                    --I_rd_en     <= i_fval and i_lval;
                    --II_rd_en    <= i_fval and i_lval; 
                end if;
            end if;
        end if;
    end process;

    P_CALC : process(clk) 
    begin 
        if rising_edge(clk) then
            I_dout_temp <= I_dout;
            I_dout_temp_temp <= I_dout_temp;
            
            I_diff_res <= signed('0' & I_dout) - signed('0' & I_dout_temp_temp);
            II_diff_res <= signed('0' & i_video)- signed('0' & II_dout);
            I_mul_res <= unsigned(I_diff_res * I_diff_res); 
            II_mul_res <= unsigned( II_diff_res * II_diff_res);
            add_res <= unsigned('0' & I_mul_res) + unsigned('0' & II_mul_res);

        end if;
    end process;

    P_DELAY : process(clk)
    begin 
        if rising_edge(clk) then
            sr_fval <= i_fval & sr_fval(sr_fval'left  downto 1);
            sr_lval <= i_lval & sr_lval(sr_lval'left  downto 1); 

        end if;
    end process;

    o_fval <= sr_fval(0);
    o_lval <= sr_lval(0);


    P_BIN : process(clk) 
    begin 
        if rising_edge(clk) and o_tvalid = '1' then 
            if i_bin_en = '1' then 
                if(unsigned(sqrt_out_data) >= unsigned(i_bin_thres)  ) then 
                    o_video <= "11111111";
                else
                    o_video <= "00000000";
                end if;
            else
                o_video <= sqrt_out_data;
            end if;
        end if; 
    end process;

    u_line_fifo_0 : fifo_generator_0
        PORT MAP (
            clk   => clk,
            srst  => rst,
            din   => I_din,
            wr_en => I_wr_en,
            rd_en => I_rd_en,
            dout  => I_dout,
            full  => open,
            empty => open
        );
    u_line_fifo_1 : fifo_generator_1
        PORT MAP (
            clk   => clk,
            srst  => rst,
            din   => II_din,
            wr_en => II_wr_en,
            rd_en => II_rd_en,
            dout  => II_dout,
            full  => open,
            empty => open
        );
    u_cordic : cordic_0
        PORT MAP(
            aclk                    =>  clk,
            s_axis_cartesian_tvalid =>  '1',--i_tvalid,
            s_axis_cartesian_tdata  =>  sqrt_in_data,
            m_axis_dout_tdata       =>  sqrt_out_data,
            m_axis_dout_tvalid      =>  o_tvalid      
        );



end Behavioral;
