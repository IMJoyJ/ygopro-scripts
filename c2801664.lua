--戦華の雄－張徳
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：自己场上有「战华」怪兽2只以上存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡的攻击力在自己回合内上升对方场上的怪兽数量×300。
-- ③：对方场上的怪兽数量比自己场上的怪兽多的场合才能发动。这个回合，这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。
function c2801664.initial_effect(c)
	-- ①：自己场上有「战华」怪兽2只以上存在的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(2801664,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,2801664)
	e1:SetCondition(c2801664.spcon)
	e1:SetTarget(c2801664.sptg)
	e1:SetOperation(c2801664.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的攻击力在自己回合内上升对方场上的怪兽数量×300。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	-- 【真实脚本缺陷/YGO302】单卡永续效果 `e2`（EFFECT_TYPE_SINGLE / EFFECT_UPDATE_ATTACK）设置了 `SetRange(LOCATION_MZONE)` 但未设置 `EFFECT_FLAG_SINGLE_RANGE`。据 `ocgcore/effect.cpp:64`，仅当具有 `EFFECT_FLAG_SINGLE_RANGE` 时引擎才会检查 `in_range(phandler)` 与表侧/启用状态，因此该范围限制完全不生效。实战影响：在自己回合内即使本卡不在怪兽区（如手卡、墓地、除外区或里侧表示），攻击力数值也会被加上对方怪兽数×300，可能影响检索/特召等参照攻击力条件的效果判定。正确写法：补充 `e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)`。
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c2801664.atkcon)
	e2:SetValue(c2801664.atkval)
	c:RegisterEffect(e2)
	-- ③：对方场上的怪兽数量比自己场上的怪兽多的场合才能发动。这个回合，这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(2801664,1))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,2801665)
	e3:SetCondition(c2801664.xatkcon)
	e3:SetTarget(c2801664.xatktg)
	e3:SetOperation(c2801664.xatkop)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选表侧表示且卡名含有「战华」(0x137)的怪兽
function c2801664.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x137)
end
-- 效果①的发动条件：检查自己场上是否有至少2只表侧表示「战华」怪兽
function c2801664.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定己方怪兽区是否存在至少2只满足cfilter条件的卡
	return Duel.IsExistingMatchingCard(c2801664.cfilter,tp,LOCATION_MZONE,0,2,nil)
end
-- 效果①的目标函数：检查怪兽区空位及本卡能否从手卡特殊召唤
function c2801664.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计特殊召唤本卡1只
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的处理函数：确认本卡仍与效果保持联系后将其特殊召唤至自己场上
function c2801664.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- 效果②的适用条件：检查当前是否是本卡控制者的回合
function c2801664.atkcon(e)
	-- 判定当前回合玩家是否等于本卡控制者
	return Duel.GetTurnPlayer()==e:GetHandlerPlayer()
end
-- 效果②的攻击力数值计算函数：返回对方怪兽区怪兽数量乘以300
function c2801664.atkval(e,c)
	-- 获取对方场上的怪兽数量并乘以300作为攻击力增益值
	return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),0,LOCATION_MZONE)*300
end
-- 效果③的发动条件：检查对方场上怪兽数量是否多于自己场上，且当前回合能进入战斗阶段
function c2801664.xatkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 比较自己怪兽区的怪兽数量是否严格小于对方怪兽区的怪兽数量
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)<Duel.GetFieldGroupCount(1-tp,LOCATION_MZONE,0)
		-- 且判定回合玩家本回合是否能够进入战斗阶段
		and Duel.IsAbleToEnterBP()
end
-- 效果③的目标函数：检查本卡目前尚未受到追加向怪兽攻击效果(EFFECT_EXTRA_ATTACK_MONSTER)影响
function c2801664.xatktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return not c:IsHasEffect(EFFECT_EXTRA_ATTACK_MONSTER) end
end
-- 效果③的处理函数：若本卡仍与效果保持联系，则赋予本回合最多2次向怪兽攻击的效果
function c2801664.xatkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 这个回合，这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。（设置EFFECT_EXTRA_ATTACK_MONSTER值为1，表示额外可攻击1次，即合计最多2次）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(1)
		c:RegisterEffect(e1)
	end
end
