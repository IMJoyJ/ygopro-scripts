--選律のヴァルモニカ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上有「异响鸣」怪兽卡存在的场合，从以下效果选1个适用。自己场上有「异响鸣」连接怪兽存在的场合，可以选两方适用。
-- ●自己回复500基本分。这个回合中，对方不能把自己场上的「异响鸣」怪兽卡作为效果的对象。
-- ●自己受到500伤害。那之后，可以把对方场上1只效果怪兽的效果直到回合结束时无效。
local s,id,o=GetID()
-- 注册卡片的唯一效果e1：通常陷阱「选律之异响鸣」的发动效果。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上有「异响鸣」怪兽卡存在的场合，从以下效果选1个适用。自己场上有「异响鸣」连接怪兽存在的场合，可以选两方适用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	-- 【真缺陷/YGO402】SetCategory中误含了CATEGORY_DESTROY和CATEGORY_TOHAND，但本卡效果及activate函数完全没有破坏或回手操作（疑似复制模板残留），反而漏掉了对应无效怪兽效果的CATEGORY_DISABLE，建议改为CATEGORY_RECOVER+CATEGORY_DAMAGE+CATEGORY_DISABLE。
	e1:SetCategory(CATEGORY_RECOVER+CATEGORY_DESTROY+CATEGORY_DAMAGE+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 筛选表侧表示、字段为「异响鸣」（0x1a3）且原本卡片类型为怪兽的卡（包含位于灵摆区的「异响鸣」怪兽卡）。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1a3) and c:GetOriginalType()&TYPE_MONSTER>0
end
-- 发动条件函数：检查自己场上是否存在符合条件的表侧「异响鸣」怪兽卡。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上（LOCATION_ONFIELD）是否有至少1张满足cfilter条件的卡。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
-- 筛选自己怪兽区表侧表示的「异响鸣」连接怪兽。
function s.afilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1a3) and c:IsType(TYPE_LINK)
end
-- 效果处理函数：根据是否控制「异响鸣」连接怪兽决定选项，依次执行回复+取对象抗性、受到伤害+无效对方怪兽效果的处理。
function s.activate(e,tp,eg,ep,ev,re,r,rp,op)
	if op==nil and not s.condition(e,tp) then return end
	local c=e:GetHandler()
	if op==nil then
		-- 检查自己怪兽区是否存在表侧「异响鸣」连接怪兽，决定是否解锁“选两方适用”选项。
		local chk=Duel.IsExistingMatchingCard(s.afilter,tp,LOCATION_MZONE,0,1,nil)
		-- 向玩家tp展示可选项：选项1为回复500LP，选项2为受到500伤害，满足chk时追加选项3为两方适用。
		op=aux.SelectFromOptions(tp,
			{true,aux.Stringid(id,1)},  --"自己回复500基本分"
			{true,aux.Stringid(id,2)},  --"自己受到500伤害"
			{chk,aux.Stringid(id,3)})  --"选两方适用"
	end
	-- 若选择了包含回复的选项（op位掩码含1），则使自己回复500基本分并确认实际回复值大于0。
	if op&1>0 and Duel.Recover(tp,500,REASON_EFFECT)>0 then
		-- ●自己回复500基本分。这个回合中，对方不能把自己场上的「异响鸣」怪兽卡作为效果的对象。 ●自己受到500伤害。那之后，可以把对方场上1只效果怪兽的效果直到回合结束时无效。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		-- 【真缺陷/YGO317】注册为Duel.RegisterEffect的场地级取对象抗性EFFECT_CANNOT_BE_EFFECT_TARGET缺少EFFECT_FLAG_IGNORE_IMMUNE标志，若己方场上有处于“不受其他卡效果影响”状态的全抗怪兽，该取对象抗性将无法正常对其适用；建议补充e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)。
		e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		e1:SetTargetRange(LOCATION_ONFIELD,0)
		e1:SetTarget(s.target)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 设置过滤值aux.tgoval，仅禁止对方玩家将符合条件的卡作为效果对象。
		e1:SetValue(aux.tgoval)
		-- 将持续到回合结束时的不能成为对方效果对象的场地效果注册到玩家tp上。
		Duel.RegisterEffect(e1,tp)
		-- 若同时适用两方效果（op==3），则插入BreakEffect使回复分支与伤害分支视为不同时处理。
		if op==3 then Duel.BreakEffect() end
	end
	-- 若选择了包含伤害的选项（op位掩码含2），则使自己受到500点效果伤害并确认实际伤害值大于0。
	if op&2>0 and Duel.Damage(tp,500,REASON_EFFECT)>0 then
		-- 获取对方怪兽区所有可以被无效的表侧表示效果怪兽组g。
		local g=Duel.GetMatchingGroup(aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,nil)
		-- 若对方场上有可无效的效果怪兽，询问自己是否要将其效果无效。
		if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then  --"是否把对方1只怪兽的效果无效？"
			-- 提示玩家选择要无效效果的对方怪兽。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 为选中的怪兽显示被选中（广义对象）的动画提示。
			Duel.HintSelection(sg)
			local tc=sg:GetFirst()
			-- 插入BreakEffect，使造成伤害与无效怪兽效果视为不同时处理。
			Duel.BreakEffect()
			-- 将与tc相关的连锁效果一并无效化，若tc被翻为里侧表示等情况则重置。
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			-- 直到回合结束时把选中的对方效果怪兽的效果无效（注册EFFECT_DISABLE与EFFECT_DISABLE_EFFECT）。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			tc:RegisterEffect(e2)
		end
	end
end
-- 抗性效果的过滤函数：限定为自己场上字段为「异响鸣」（0x1a3）且原本类型为怪兽的卡。
function s.target(e,c)
	return c:IsSetCard(0x1a3) and c:GetOriginalType()&TYPE_MONSTER>0
end
