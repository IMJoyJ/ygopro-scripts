--フェイク・エクスプロージョン・ペンタ
-- 效果：
-- 对方怪兽的攻击宣言时才能发动。怪兽不会被那次战斗破坏，伤害计算后从自己的手卡或者墓地把1只「召唤反应机·大式」特殊召唤。
function c41234315.initial_effect(c)
	-- 对方怪兽的攻击宣言时才能发动。怪兽不会被那次战斗破坏，伤害计算后从自己的手卡或者墓地把1只「召唤反应机·大式」特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c41234315.condition)
	e1:SetOperation(c41234315.activate)
	c:RegisterEffect(e1)
end
-- 发动条件：确认宣言攻击的怪兽控制者为对方（1-tp）
function c41234315.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:GetFirst():IsControler(1-tp)
end
-- 卡的发动处理：赋予攻击怪兽与被攻击怪兽本次伤害阶段不会被战斗破坏的效果，并注册一个伤害计算后强制发动的特殊召唤效果 e3
function c41234315.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次攻击宣言的攻击怪兽
	local a=Duel.GetAttacker()
	-- 获取本次攻击宣言的攻击对象怪兽（直接攻击时为 nil）
	local d=Duel.GetAttackTarget()
	if a then
		-- 怪兽不会被那次战斗破坏（给攻击怪兽赋予 EFFECT_INDESTRUCTABLE_BATTLE，持续至本次伤害阶段结束）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		e1:SetReset(RESET_PHASE+PHASE_DAMAGE)
		a:RegisterEffect(e1)
	end
	if d then
		-- 怪兽不会被那次战斗破坏（若存在被攻击怪兽，也赋予 EFFECT_INDESTRUCTABLE_BATTLE 至本次伤害阶段结束）。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e2:SetValue(1)
		e2:SetReset(RESET_PHASE+PHASE_DAMAGE)
		d:RegisterEffect(e2)
	end
	-- 伤害计算后从自己的手卡或者墓地把1只「召唤反应机·大式」特殊召唤。（真实缺陷[YGO265]：据官方 FAQ cid=8066，该伤害计算后特召效果会入连锁发动，但 e3 仅声明 CATEGORY_SPECIAL_SUMMON 而缺少 CATEGORY_GRAVE_SPSUMMON，且未设置 SetTarget/SetOperationInfo 标注 LOCATION_GRAVE，导致《屋敷童》《闭锁世界的冥神》无法连锁；正确写法应补充 CATEGORY_GRAVE_SPSUMMON 并添加 SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)）
	local e3=Effect.CreateEffect(e:GetHandler())
	e3:SetDescription(aux.Stringid(41234315,0))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BATTLED)
	e3:SetOperation(c41234315.spop)
	e3:SetReset(RESET_PHASE+PHASE_DAMAGE)
	-- 为自己玩家注册上述伤害计算后触发的强制诱发效果 e3
	Duel.RegisterEffect(e3,tp)
end
-- 过滤函数：判定卡 c 是否为「召唤反应机·大式」（89493368）且能被正常特殊召唤
function c41234315.spfilter(c,e,tp)
	return c:IsCode(89493368) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- e3（伤害计算后）的效果处理：若有怪兽区空位，从自己手卡·墓地（0x12）选1只不受王家长眠之谷影响的「召唤反应机·大式」特殊召唤
function c41234315.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己主要怪兽区是否至少有1个空位，无空位则直接终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家显示「请选择要特殊召唤的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡和墓地（0x12=LOCATION_HAND+LOCATION_GRAVE）选择1只满足过滤条件且不受王家长眠之谷影响的「召唤反应机·大式」
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c41234315.spfilter),tp,0x12,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 【真实脚本缺陷 YGO265】将选中的「召唤反应机·大式」表侧特殊召唤到自己场上。问题1：外层发动效果 e3 缺少 CATEGORY_GRAVE_SPSUMMON 分类且未在 SetTarget 中通过 SetOperationInfo 标注 LOCATION_GRAVE，导致官方裁定可连锁的《屋敷童》《闭锁世界的冥神》无法连锁（应补齐该分类与 OperationInfo）；问题2：此处传 nocheck=true, nolimit=true 与第 45 行 spfilter 中 IsCanBeSpecialSummoned(...,false,false) 不一致（因目标怪兽无召唤限制，此点实际影响极小）。
		Duel.SpecialSummon(g,0,tp,tp,true,true,POS_FACEUP)
	end
end
