--涅槃の超魔導剣士
-- 效果：
-- ←8 【灵摆】 8→
-- ①：自己的灵摆怪兽攻击的场合，那只怪兽不会被那次战斗破坏，那次战斗发生的对自己的战斗伤害变成0。
-- ②：自己的灵摆怪兽攻击的伤害步骤结束时发动。对方场上的全部怪兽的攻击力直到回合结束时下降攻击的那只怪兽的攻击力数值。
-- 【怪兽效果】
-- 调整＋调整以外的同调怪兽1只以上
-- 这张卡同调召唤的场合，可以用自己场上1只灵摆召唤的灵摆怪兽当作调整使用。
-- ①：这张卡用灵摆召唤的灵摆怪兽为调整作同调召唤成功的场合，以自己墓地1张卡为对象才能发动。那张卡加入手卡。
-- ②：这张卡战斗破坏对方怪兽时才能发动。对方基本分变成一半。
-- ③：怪兽区域的这张卡被战斗·效果破坏的场合才能发动。这张卡在自己的灵摆区域放置。
function c80896940.initial_effect(c)
	c:EnableReviveLimit()
	-- 为这张卡添加灵摆怪兽属性，但不注册灵摆区域“卡的发动”的基础效果（此处由其他流程处理）
	aux.EnablePendulumAttribute(c,false)
	-- 添加同调召唤手续：调整＋调整以外的同调怪兽1只以上，允许用满足 matfilter1 的灵摆召唤灵摆怪兽当作调整（真实缺陷 YGO318：aux.NonTuner(Card.IsType,TYPE_SYNCHRO) 使用了通用接口 Card.IsType 而非同调素材专用接口 Card.IsSynchroType，当魔陷区存在被当作怪兽使用的同调怪兽时无法正确匹配；应改为 Card.IsSynchroType）
	aux.AddSynchroMixProcedure(c,c80896940.matfilter1,nil,nil,aux.NonTuner(Card.IsType,TYPE_SYNCHRO),1,99)
	-- ①：自己的灵摆怪兽攻击的场合，那只怪兽不会被那次战斗破坏，那次战斗发生的对自己的战斗伤害变成0。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_PZONE)
	e3:SetCondition(c80896940.indcon)
	e3:SetOperation(c80896940.indop)
	c:RegisterEffect(e3)
	-- ②：自己的灵摆怪兽攻击的伤害步骤结束时发动。对方场上的全部怪兽的攻击力直到回合结束时下降攻击的那只怪兽的攻击力数值。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(80896940,2))  --"攻击力下降"
	e4:SetCategory(CATEGORY_ATKCHANGE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_DAMAGE_STEP_END)
	e4:SetRange(LOCATION_PZONE)
	e4:SetCondition(c80896940.atkcon)
	e4:SetOperation(c80896940.atkop)
	c:RegisterEffect(e4)
	-- ①：这张卡用灵摆召唤的灵摆怪兽为调整作同调召唤成功的场合，以自己墓地1张卡为对象才能发动。那张卡加入手卡。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(80896940,3))  --"加入手卡"
	e5:SetCategory(CATEGORY_TOHAND)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_SPSUMMON_SUCCESS)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e5:SetCondition(c80896940.thcon)
	e5:SetTarget(c80896940.thtg)
	e5:SetOperation(c80896940.thop)
	c:RegisterEffect(e5)
	-- 注册同调素材检查效果：用于判断本次同调召唤是否以灵摆召唤的灵摆怪兽当作调整使用，并将结果标记到 e5 的 Label
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_MATERIAL_CHECK)
	e0:SetValue(c80896940.valcheck)
	e0:SetLabelObject(e5)
	c:RegisterEffect(e0)
	-- ②：这张卡战斗破坏对方怪兽时才能发动。对方基本分变成一半。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(80896940,4))  --"基本分变成一半"
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_BATTLE_DESTROYING)
	-- 发动条件：调用 aux.bdocon 检查这张卡是否与本次战斗关联且战斗破坏了对方怪兽
	e6:SetCondition(aux.bdocon)
	e6:SetOperation(c80896940.lpop)
	c:RegisterEffect(e6)
	-- ③：怪兽区域的这张卡被战斗·效果破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(80896940,5))  --"这张卡在灵摆区域放置"
	e7:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e7:SetCode(EVENT_DESTROYED)
	e7:SetProperty(EFFECT_FLAG_DELAY)
	e7:SetCondition(c80896940.pencon)
	e7:SetTarget(c80896940.pentg)
	e7:SetOperation(c80896940.penop)
	c:RegisterEffect(e7)
end
c80896940.material_type=TYPE_SYNCHRO
-- 同调调整位置素材过滤：允许真正的调整，或者灵摆召唤出来的灵摆怪兽当作调整使用
function c80896940.matfilter1(c,syncard)
	return c:IsTuner(syncard) or (c:IsType(TYPE_PENDULUM) and c:IsSummonType(SUMMON_TYPE_PENDULUM))
end
-- 灵摆效果①的适用条件：攻击宣言的怪兽是自己场上的灵摆怪兽（注：未判空 a）
function c80896940.indcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗的攻击怪兽
	local a=Duel.GetAttacker()
	return a:IsType(TYPE_PENDULUM) and a:IsControler(tp)
end
-- 灵摆效果①的处理：给攻击的自己灵摆怪兽赋予本次伤害计算阶段内不会被战斗破坏且不受战斗伤害的效果
function c80896940.indop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗的攻击怪兽
	local tc=Duel.GetAttacker()
	-- 那只怪兽不会被那次战斗破坏
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(1)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
	tc:RegisterEffect(e1)
	-- 那次战斗发生的对自己的战斗伤害变成0
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e2:SetValue(1)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
	tc:RegisterEffect(e2)
end
-- 灵摆效果②的发动条件：攻击怪兽仍与本次战斗关联，且是自己场上的灵摆怪兽
function c80896940.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗的攻击怪兽
	local a=Duel.GetAttacker()
	return a and a:IsRelateToBattle() and a:IsType(TYPE_PENDULUM) and a:IsControler(tp)
end
-- 灵摆效果②的处理：获取对方场上全部表侧表示怪兽，使它们的攻击力直到回合结束时下降攻击怪兽当前攻击力的数值
function c80896940.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方怪兽区域所有表侧表示的怪兽
	local tg=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	local tc=tg:GetFirst()
	while tc do
		-- 获取攻击怪兽当前的攻击力数值
		local atk=Duel.GetAttacker():GetAttack()
		-- 对方场上的全部怪兽的攻击力直到回合结束时下降攻击的那只怪兽的攻击力数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		tc=tg:GetNext()
	end
end
-- 怪兽效果①的发动条件：这张卡是同调召唤出场，且素材检查标记表明使用了灵摆召唤的灵摆怪兽当作调整
function c80896940.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) and e:GetLabel()==1
end
-- 怪兽效果①的发动检查与取对象：检查自己墓地是否存在可加入手卡的卡并选择1张作为对象
function c80896940.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and chkc:IsAbleToHand() end
	-- 检查自己墓地中是否存在至少1张可成为对象并加入手卡的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示自己玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1张可加入手卡的卡作为对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记操作信息：预计将选中的1张墓地卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 怪兽效果①的处理：对象卡仍与效果关联时，将其加入手卡
function c80896940.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡加入手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- 素材检查辅助过滤函数：筛选灵摆召唤出来的灵摆怪兽
function c80896940.mfilter(c)
	return c:IsType(TYPE_PENDULUM) and c:IsSummonType(SUMMON_TYPE_PENDULUM)
end
-- 同调素材检查回调：尝试将素材中的每只灵摆召唤灵摆怪兽移出后，判断其余素材是否均为非调整同调怪兽，据此设置 e5 的 Label 标记
function c80896940.valcheck(e,c)
	local g=c:GetMaterial()
	local tg=g:Filter(c80896940.mfilter,nil)
	-- 遍历素材中所有灵摆召唤的灵摆怪兽
	for tc in aux.Next(tg) do
		g:RemoveCard(tc)
		-- 检查其余素材是否全部为调整以外的同调怪兽（同样存在 YGO318 类隐患：此处 aux.NonTuner 传入了 Card.IsType 而非 Card.IsSynchroType）
		local flag=g:FilterCount(aux.NonTuner(Card.IsType,TYPE_SYNCHRO),nil,c)==g:GetCount()
		g:AddCard(tc)
		if flag then
			e:GetLabelObject():SetLabel(1)
			return
		end
	end
	e:GetLabelObject():SetLabel(0)
end
-- 怪兽效果②的处理：将对方当前基本分减半（奇数时向上取整）
function c80896940.lpop(e,tp,eg,ep,ev,re,r,rp)
	-- 设置对方当前 LP 为原数值的一半（math.ceil 向上取整）
	Duel.SetLP(1-tp,math.ceil(Duel.GetLP(1-tp)/2))
end
-- 怪兽效果③的发动条件：这张卡在怪兽区域被战斗或效果破坏，且当前为表侧表示
function c80896940.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return bit.band(r,REASON_EFFECT+REASON_BATTLE)~=0 and c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 怪兽效果③的发动检查：检查自己灵摆区域是否至少有1个空位
function c80896940.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己左侧或右侧灵摆区域（序号0或1）是否存在空位
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- 怪兽效果③的处理：若这张卡仍与效果关联，则将其以表侧表示放置到自己的灵摆区域
function c80896940.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示移动到自己的灵摆区域
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
