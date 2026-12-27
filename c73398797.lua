--白竜の聖騎士
-- 效果：
-- 「白龙降临」降临。
-- ①：这张卡向里侧守备表示怪兽攻击的伤害步骤开始时发动。那只里侧守备表示怪兽破坏。
-- ②：把这张卡解放才能发动。从手卡·卡组把1只「青眼白龙」特殊召唤。这个回合，自己的「青眼白龙」不能攻击。
function c73398797.initial_effect(c)
	-- 记录此卡文本中记载了「青眼白龙」（89631139）与「白龙降临」（9786492）的卡名（对应「「白龙降临」降临。」等关联检索）。
	aux.AddCodeList(c,89631139,9786492)
	c:EnableReviveLimit()
	-- ①：这张卡向里侧守备表示怪兽攻击的伤害步骤开始时发动。那只里侧守备表示怪兽破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(73398797,0))  --"破坏"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_BATTLE_START)
	e1:SetCondition(c73398797.descon)
	e1:SetTarget(c73398797.destg)
	e1:SetOperation(c73398797.desop)
	c:RegisterEffect(e1)
	-- ②：把这张卡解放才能发动。从手卡·卡组把1只「青眼白龙」特殊召唤。这个回合，自己的「青眼白龙」不能攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(73398797,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCost(c73398797.spcost)
	e2:SetTarget(c73398797.sptg)
	e2:SetOperation(c73398797.spop)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动条件函数：判定攻击者是否为这张卡自身，且攻击目标为里侧守备表示怪兽。
function c73398797.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前战斗的攻击目标怪兽并存入局部变量 d。
	local d=Duel.GetAttackTarget()
	-- 确认攻击者为本卡自身、攻击目标 d 存在且当前表示形式为里侧守备表示。
	return e:GetHandler()==Duel.GetAttacker() and d and d:IsPosition(POS_FACEDOWN_DEFENSE)
end
-- 定义①效果的目标处理函数（必发效果，chk==0 直接返回 true，并登记破坏操作信息）。
function c73398797.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记当前连锁将破坏攻击目标怪兽的操作信息（CATEGORY_DESTROY，数量 1）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,Duel.GetAttackTarget(),1,0,0)
end
-- 定义①效果的实际处理函数：若攻击目标仍与本次战斗相关则以效果破坏之。
function c73398797.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取当前战斗的攻击目标怪兽并存入局部变量 d。
	local d=Duel.GetAttackTarget()
	if d:IsRelateToBattle() then
		-- 将里侧守备表示的攻击目标 d 以效果破坏。
		Duel.Destroy(d,REASON_EFFECT)
	end
end
-- 定义②效果的代价函数：检查本卡能否解放，并在支付时以代价方式解放本卡。
function c73398797.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将本卡自身作为发动代价解放（REASON_COST）。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 定义②效果的特殊召唤筛选函数：卡名为「青眼白龙」（89631139）且可以被本效果正常特殊召唤。
function c73398797.spfilter(c,e,tp)
	return c:IsCode(89631139) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的目标处理函数：检查解放本卡后自己怪兽区是否有空位（>-1）且手卡·卡组存在可特殊召唤的「青眼白龙」。
function c73398797.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：由于发动代价会解放场上的本卡腾出 1 个怪兽区格子，因此要求当前可用怪兽区数量大于 -1。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 发动前检查：确认自己手卡或卡组中至少存在 1 只满足 spfilter 条件的「青眼白龙」。
		and Duel.IsExistingMatchingCard(c73398797.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记当前连锁将从自己手卡·卡组特殊召唤 1 只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- 定义②效果的实际处理函数：从手卡·卡组特召「青眼白龙」并注册回合结束前不能攻击的限制（【缺陷提醒】第 55 行早退 return 会跳过尾部自肃注册，且第 63 行 SetTargetRange 误设为双方场地）。
function c73398797.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 / YGO356】检查自己怪兽区无空位时直接顶层早退 return，导致后方注册的「这个回合「青眼白龙」不能攻击」回合自肃 Duel.RegisterEffect 被跳过！按 OCG 规则即使效果处理时怪兽区已满未能特殊召唤，该无条件回合限制仍应适用；正确写法应改为 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then ... end 包裹前半段特殊召唤逻辑，让尾部自肃始终执行。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己的手卡·卡组选择 1 只满足 spfilter 条件的「青眼白龙」。
	local g=Duel.SelectMatchingCard(tp,c73398797.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
	-- 将选中的「青眼白龙」以表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	-- 这个回合，自己的「青眼白龙」不能攻击。（【额外问题】第 63 行 SetTargetRange(LOCATION_MZONE,LOCATION_MZONE) 将禁止攻击范围设为了双方怪兽区，与卡文「自己的『青眼白龙』不能攻击」不符，应为 LOCATION_MZONE,0。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	-- 设置该禁止攻击永续限制的目标过滤条件：卡名为「青眼白龙」（89631139）的怪兽。
	e1:SetTarget(aux.TargetBoolFunction(Card.IsCode,89631139))
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将该不能攻击的回合限制效果注册到玩家 tp 上。
	Duel.RegisterEffect(e1,tp)
end
