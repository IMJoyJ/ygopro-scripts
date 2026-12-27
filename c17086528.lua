--相生の魔術師
-- 效果：
-- ←8 【灵摆】 8→
-- ①：1回合1次，以自己场上1只超量怪兽和1只5星以上的怪兽为对象才能发动。那只超量怪兽的阶级直到回合结束时变成和那只5星以上的怪兽的等级数值相同。
-- ②：自己场上的卡比对方场上多的场合，这张卡的灵摆刻度变成4。
-- 【怪兽效果】
-- ①：这张卡的战斗发生的对对方的战斗伤害变成0。
-- ②：1回合1次，以这张卡以外的自己场上1只怪兽为对象才能发动。这张卡的攻击力直到回合结束时变成和那只怪兽相同。
function c17086528.initial_effect(c)
	-- 为「相生之魔术师」注册灵摆怪兽通用属性（包括灵摆卡的发动与灵摆召唤，默认刻度←8 8→）
	aux.EnablePendulumAttribute(c)
	-- ①：1回合1次，以自己场上1只超量怪兽和1只5星以上的怪兽为对象才能发动。那只超量怪兽的阶级直到回合结束时变成和那只5星以上的怪兽的等级数值相同。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetTarget(c17086528.rktg)
	e2:SetOperation(c17086528.rkop)
	c:RegisterEffect(e2)
	-- ②：自己场上的卡比对方场上多的场合，这张卡的灵摆刻度变成4。（同时克隆应用到右刻度 e4）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CHANGE_LSCALE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_PZONE)
	e3:SetCondition(c17086528.slcon)
	e3:SetValue(4)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_CHANGE_RSCALE)
	c:RegisterEffect(e4)
	-- ①：这张卡的战斗发生的对对方的战斗伤害变成0。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_NO_BATTLE_DAMAGE)
	c:RegisterEffect(e5)
	-- ②：1回合1次，以这张卡以外的自己场上1只怪兽为对象才能发动。这张卡的攻击力直到回合结束时变成和那只怪兽相同。（注意：atkop 内第 98 行 SetReset 缺少 RESET_DISABLE，见 id 28 说明）
	local e6=Effect.CreateEffect(c)
	e6:SetCategory(CATEGORY_ATKCHANGE)
	e6:SetType(EFFECT_TYPE_IGNITION)
	e6:SetRange(LOCATION_MZONE)
	e6:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e6:SetCountLimit(1)
	e6:SetTarget(c17086528.atktg)
	e6:SetOperation(c17086528.atkop)
	c:RegisterEffect(e6)
end
-- 灵摆效果①的超量怪兽对象过滤函数：表侧表示的超量怪兽，且自己场上存在其他等级5以上且等级与其当前阶级不同的表侧怪兽
function c17086528.rkfilter(c,tp)
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
		-- 检查场上是否存在除该超量怪兽外的可取对象、等级5以上且等级不等于其当前阶级的表侧怪兽
		and Duel.IsExistingTarget(c17086528.lvfilter,tp,LOCATION_MZONE,0,1,c,c:GetRank())
end
-- 灵摆效果①的等级怪兽对象过滤函数：表侧表示、等级5以上且等级不等于指定阶级的怪兽
function c17086528.lvfilter(c,rk)
	return c:IsFaceup() and c:IsLevelAbove(5) and not c:IsLevel(rk)
end
-- 灵摆效果①的发动检测与取对象函数：先选1只超量怪兽记录在 LabelObject，再选1只等级5以上的怪兽作为对象
function c17086528.rktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检测自己怪兽区是否存在可同时配对取对象的超量怪兽与等级5以上怪兽
	if chk==0 then return Duel.IsExistingTarget(c17086528.rkfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向操作玩家发出提示：请选择效果对象（超量怪兽）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从自己怪兽区选择1只满足配对条件的超量怪兽作为第1个对象
	local g=Duel.SelectTarget(tp,c17086528.rkfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	e:SetLabelObject(g:GetFirst())
	-- 向操作玩家发出提示：请选择效果对象（5星以上怪兽）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从自己怪兽区选择1只除第1个对象外、等级5以上且等级不等于该超量怪兽阶级的怪兽作为第2个对象
	Duel.SelectTarget(tp,c17086528.lvfilter,tp,LOCATION_MZONE,0,1,1,g:GetFirst(),g:GetFirst():GetRank())
end
-- 灵摆效果①的处理函数：确认两只对象仍表侧存在且与效果有关联后，将超量怪兽的阶级改为与等级怪兽当前等级相同，持续至回合结束
function c17086528.rkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 获取当前连锁的全部对象卡片组，以便从中区分出作为等级参照的第2只怪兽
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local lc=tg:GetFirst()
	if lc==tc then lc=tg:GetNext() end
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and lc:IsRelateToEffect(e) and lc:IsFaceup() and lc:IsLevelAbove(5) then
		-- 那只超量怪兽的阶级直到回合结束时变成和那只5星以上的怪兽的等级数值相同。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_RANK)
		e1:SetValue(lc:GetLevel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 灵摆效果②的适用条件函数：比较自己与对方场上的卡片总数
function c17086528.slcon(e)
	local tp=e:GetHandlerPlayer()
	-- 返回自己场上的卡数量是否严格大于对方场上的卡数量
	return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)>Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)
end
-- 怪兽效果②的对象过滤函数：表侧表示且当前攻击力与「相生之魔术师」不同的怪兽
function c17086528.atkfilter(c,atk)
	return c:IsFaceup() and not c:IsAttack(atk)
end
-- 怪兽效果②的发动检测与取对象函数：检查并选择这张卡以外的自己场上1只攻击力不同的表侧怪兽为对象
function c17086528.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local atk=c:GetAttack()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=c and c17086528.atkfilter(chkc,atk) end
	-- 检测自己怪兽区是否存在除自身外攻击力与自身不同的可取对象表侧怪兽
	if chk==0 then return Duel.IsExistingTarget(c17086528.atkfilter,tp,LOCATION_MZONE,0,1,c,atk) end
	-- 向操作玩家发出提示：请选择效果对象（要参照攻击力的怪兽）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从自己怪兽区选择这张卡以外的1只表侧且攻击力不同的怪兽作为对象
	Duel.SelectTarget(tp,c17086528.atkfilter,tp,LOCATION_MZONE,0,1,1,c,atk)
end
-- 怪兽效果②的处理函数：在双方均表侧且与效果有关联时，将这张卡的攻击力改为与对象怪兽相同至回合结束（存在缺少 RESET_DISABLE 的缺陷，见 id 28）
function c17086528.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象怪兽卡
	local tc=Duel.GetFirstTarget()
	local atk=tc:GetAttack()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这张卡的攻击力直到回合结束时变成和那只怪兽相同。（注意：第 98 行缺少 RESET_DISABLE，见 id 28）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(atk)
		-- 【真实缺陷/YGO401】官方 FAQ 18191 直接点名「相生の魔術師」，且本卡官方 FAQ（cid=11788）明确其怪兽效果被无效时『攻击力变成与对象相同』的适用会消失且不再恢复。当前 SetReset 未包含 RESET_DISABLE，按 ocgcore（card.cpp:1750 / field.cpp:2066），若同回合内「无限泡影」「效果遮蒙者」或「技能抽取」等无效状态先行结束/离场，e1 不会被永久重置而导致攻击力错误回弹；应改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
