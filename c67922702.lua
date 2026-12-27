--幻獣機テザーウルフ
-- 效果：
-- ①：这张卡召唤成功的场合发动。在自己场上把1只「幻兽机衍生物」（机械族·风·3星·攻/守0）特殊召唤。
-- ②：这张卡的等级上升自己场上的「幻兽机衍生物」的等级的合计数值。
-- ③：只要自己场上有衍生物存在，这张卡不会被战斗·效果破坏。
-- ④：这张卡和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前1次，把自己场上1只衍生物解放才能发动。这张卡的攻击力直到回合结束时上升800。
function c67922702.initial_effect(c)
	-- ②：这张卡的等级上升自己场上的「幻兽机衍生物」的等级的合计数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_LEVEL)
	e1:SetValue(c67922702.lvval)
	c:RegisterEffect(e1)
	-- ③：只要自己场上有衍生物存在，这张卡不会被战斗·效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	-- 效果③的适用条件：调用 aux.tkfcon 检查自己场上是否存在至少1只衍生物
	e2:SetCondition(aux.tkfcon)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e3)
	-- ①：这张卡召唤成功的场合发动。在自己场上把1只「幻兽机衍生物」（机械族·风·3星·攻/守0）特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(67922702,0))  --"特殊召唤Token"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_SUMMON_SUCCESS)
	e4:SetTarget(c67922702.sptg)
	e4:SetOperation(c67922702.spop)
	c:RegisterEffect(e4)
	-- ④：这张卡和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前1次，把自己场上1只衍生物解放才能发动。这张卡的攻击力直到回合结束时上升800。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(67922702,1))  --"攻击上升"
	e5:SetCategory(CATEGORY_ATKCHANGE)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e5:SetHintTiming(TIMING_DAMAGE_STEP)
	e5:SetCondition(c67922702.atkcon)
	e5:SetCost(c67922702.atkcost)
	e5:SetOperation(c67922702.atkop)
	c:RegisterEffect(e5)
end
-- 效果②的等级增益计算函数：合计自己场上所有「幻兽机衍生物」的等级
function c67922702.lvval(e,c)
	local tp=c:GetControler()
	-- 取得自己场上卡号为「幻兽机衍生物」（31533705）的怪兽组并对其等级求和
	return Duel.GetMatchingGroup(Card.IsCode,tp,LOCATION_MZONE,0,nil,31533705):GetSum(Card.GetLevel)
end
-- 效果①的发动检查与操作信息设置：必发效果并登记衍生物与特殊召唤操作信息
function c67922702.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记当前连锁将要特殊召唤衍生物的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记当前连锁将要特殊召唤怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 效果①的处理函数：确认怪兽区有空位且可以特招该衍生物时，生成1只「幻兽机衍生物」并表侧表示特殊召唤
function c67922702.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否有空位，无空位则结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 检查玩家是否可以特殊召唤「幻兽机衍生物」（机械族·风·3星·攻/守0）
	if Duel.IsPlayerCanSpecialSummonMonster(tp,31533705,0x101b,TYPES_TOKEN_MONSTER,0,0,3,RACE_MACHINE,ATTRIBUTE_WIND) then
		-- 创建1张「幻兽机衍生物」（使用卡号67922703对应的衍生物卡图）
		local token=Duel.CreateToken(tp,67922703)
		-- 将生成的「幻兽机衍生物」表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 效果④的发动条件函数：处于与对方怪兽战斗的伤害步骤且尚未进行伤害计算
function c67922702.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的决斗阶段
	local phase=Duel.GetCurrentPhase()
	-- 检查存在战斗对象、当前为伤害步骤（PHASE_DAMAGE）且尚未完成伤害计算（对应从伤害步骤开始时到伤害计算前）
	return e:GetHandler():GetBattleTarget()~=nil and phase==PHASE_DAMAGE and not Duel.IsDamageCalculated()
end
-- 效果④的代价函数：检查本次战斗阶段该卡尚未发动过此效果且自己场上存在可解放的衍生物
function c67922702.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(67922702)==0
		-- 检查自己场上是否存在至少1只可作为代价解放的衍生物
		and Duel.CheckReleaseGroup(tp,Card.IsType,1,nil,TYPE_TOKEN) end
	-- 让玩家选择自己场上1只衍生物
	local g=Duel.SelectReleaseGroup(tp,Card.IsType,1,1,nil,TYPE_TOKEN)
	-- 将选中的衍生物作为代价解放
	Duel.Release(g,REASON_COST)
	e:GetHandler():RegisterFlagEffect(67922702,RESET_PHASE+PHASE_DAMAGE_CAL,0,1)
end
-- 效果④的处理函数：为自身注册攻击力上升800直至回合结束时的单卡效果（存在缺陷：SetReset 缺少 RESET_DISABLE，详见第80行诊断）
function c67922702.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这张卡的攻击力直到回合结束时上升800。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(800)
	-- [YGO401 真实缺陷] ④效果属于仅作用于自身的怪兽发动效果攻守变更，但 SetReset 缺少 +RESET_DISABLE。经查官方 FAQ 18191 与 ocgcore/card.cpp:1749-1768，因缺少 RESET_DISABLE，本卡在战斗后的主要阶段2等时段若被无限泡影/效果遮蒙者/技能抽取等临时无效，不仅临时无效结束后不会失去增益，甚至在被无效期间 +800 攻击力也不会失效或重置；应改为 SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end
