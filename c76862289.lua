--八俣大蛇
-- 效果：
-- 这张卡不能特殊召唤。
-- ①：这张卡给与对方战斗伤害的场合发动。自己直到手卡变成5张为止从卡组抽卡。
-- ②：这张卡召唤·反转的回合的结束阶段发动。这张卡回到持有者手卡。
function c76862289.initial_effect(c)
	-- 为这张卡注册灵魂怪兽的通用效果：通常召唤成功或反转的回合的结束阶段回到持有者手卡（对应效果②：这张卡召唤·反转的回合的结束阶段发动。这张卡回到持有者手卡）
	aux.EnableSpiritReturn(c,EVENT_SUMMON_SUCCESS,EVENT_FLIP)
	-- 这张卡不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 将该特殊召唤条件的效果值设为恒假，禁止这张卡以任何方式特殊召唤
	e1:SetValue(aux.FALSE)
	c:RegisterEffect(e1)
	-- ①：这张卡给与对方战斗伤害的场合发动。自己直到手卡变成5张为止从卡组抽卡。【脚本缺陷/YGO316】效果e4漏写e4:SetCategory(CATEGORY_DRAW)，尽管drtg已按条件设置SetOperationInfo，但依赖SetCategory判断抽卡分类的效果无法识别e4
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(76862289,1))  --"抽卡"
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_BATTLE_DAMAGE)
	e4:SetCondition(c76862289.drcon)
	e4:SetTarget(c76862289.drtg)
	e4:SetOperation(c76862289.drop)
	c:RegisterEffect(e4)
end
-- 发动条件：只有受到战斗伤害的玩家不是自己（即这张卡给与对方战斗伤害）时才满足条件
function c76862289.drcon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- 发动时处理：始终允许发动（必发效果），设置对象玩家为自己，并在当前手卡不足5张时登记抽卡操作信息
function c76862289.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 获取自己当前的手卡数量并存入变量ht
	local ht=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
	if ht<5 then
		-- 在手卡少于5张时登记操作信息，表示预计由自己抽5-ht张卡
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,5-ht)
	end
end
-- 效果处理：读取对象玩家与当前手卡数，若少于5张则抽至5张
function c76862289.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家编号并存入变量p
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 重新获取对象玩家p当前的手卡数量并存入变量ht
	local ht=Duel.GetFieldGroupCount(p,LOCATION_HAND,0)
	if ht<5 then
		-- 若当前手卡仍少于5张，则以效果原因让玩家p抽5-ht张卡。【脚本缺陷/YGO316】此处调用Duel.Draw但效果e4未调用e4:SetCategory(CATEGORY_DRAW)，漏标抽卡分类可能导致依赖SetCategory判定的效果或工具无法识别e4为抽卡效果，应在e4初始化时补写e4:SetCategory(CATEGORY_DRAW)
		Duel.Draw(p,5-ht,REASON_EFFECT)
	end
end
