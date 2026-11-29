--ダイナレスラー・キング・Tレッスル
-- 效果：
-- 「恐龙摔跤手」怪兽2只以上
-- ①：这张卡进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱卡不能发动。
-- ②：只要这张卡在怪兽区域存在，对方不能选择其他怪兽作为攻击对象。
-- ③：对方战斗阶段开始时，以对方场上1只攻击表示怪兽为对象才能发动。这次战斗阶段中，对方若不用那只怪兽攻击宣言，则不能用其他怪兽攻击宣言。没有攻击宣言的场合，作为对象的怪兽在那次战斗阶段结束时破坏。
function c77967790.initial_effect(c)
	-- 添加连接召唤手续，素材要求为「恐龙摔跤手」怪兽2只以上
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0x11a),2)
	c:EnableReviveLimit()
	-- ①：这张卡进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱卡不能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,1)
	e1:SetValue(c77967790.actlimit)
	e1:SetCondition(c77967790.actcon)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，对方不能选择其他怪兽作为攻击对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetValue(c77967790.atklimit)
	c:RegisterEffect(e2)
	-- ③：对方战斗阶段开始时，以对方场上1只攻击表示怪兽为对象才能发动。这次战斗阶段中，对方若不用那只怪兽攻击宣言，则不能用其他怪兽攻击宣言。没有攻击宣言的场合，作为对象的怪兽在那次战斗阶段结束时破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(77967790,0))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c77967790.atkcon)
	e3:SetTarget(c77967790.atktg)
	e3:SetOperation(c77967790.atkop)
	c:RegisterEffect(e3)
end
-- 限制对方发动效果的过滤器：限制所有魔法·陷阱卡的发动
function c77967790.actlimit(e,re,tp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE)
end
-- 效果①的生效条件：判断这张卡是否正在进行战斗（作为攻击怪兽或被攻击怪兽）
function c77967790.actcon(e)
	-- 检查当前攻击者或被攻击对象是否为这张卡自身
	return Duel.GetAttacker()==e:GetHandler() or Duel.GetAttackTarget()==e:GetHandler()
end
-- 攻击对象限制函数：若怪兽不是这张卡自身，则不能被对方选为攻击对象
function c77967790.atklimit(e,c)
	return c~=e:GetHandler()
end
-- 效果③的发动条件：检查当前是否为对方的回合
function c77967790.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否不是效果控制者tp
	return Duel.GetTurnPlayer()~=tp
end
-- 效果③的对象选择函数：指定对方场上1只攻击表示怪兽为对象
function c77967790.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsAttackPos() end
	-- 检查对方场上是否存在攻击表示的怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(Card.IsAttackPos,tp,0,LOCATION_MZONE,1,nil) end
	-- 发送选择提示，提示玩家选择攻击表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTACK)  --"请选择攻击表示的怪兽"
	-- 从对方怪兽区选择1只攻击表示的怪兽作为对象
	Duel.SelectTarget(tp,Card.IsAttackPos,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 效果③的处理函数：为对象怪兽附加标识并注册攻击限制、攻击监听及战斗阶段结束时的破坏效果
function c77967790.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取效果③选取的对方攻击表示怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		local fid=c:GetFieldID()
		-- 为玩家tp注册持续至战斗阶段结束的全局标识效果
		Duel.RegisterFlagEffect(tp,77967790,RESET_PHASE+PHASE_BATTLE,0,1)
		tc:RegisterFlagEffect(77967790,RESET_PHASE+PHASE_BATTLE+RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 这次战斗阶段中，对方若不用那只怪兽攻击宣言，则不能用其他怪兽攻击宣言。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetTargetRange(0,LOCATION_MZONE)
		e1:SetLabel(fid)
		e1:SetLabelObject(tc)
		e1:SetCondition(c77967790.atkcon2)
		e1:SetTarget(c77967790.atktg2)
		e1:SetReset(RESET_PHASE+PHASE_BATTLE)
		-- 注册持续至本次战斗阶段结束的全局攻击限制效果e1
		Duel.RegisterEffect(e1,tp)
		-- 监听作为对象的怪兽是否进行过攻击宣言，以此解除对方其他怪兽的攻击限制。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetCode(EVENT_ATTACK_ANNOUNCE)
		e3:SetOperation(c77967790.atkop2)
		e3:SetReset(RESET_PHASE+PHASE_BATTLE+RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e3,true)
		-- 没有攻击宣言的场合，作为对象的怪兽在那次战斗阶段结束时破坏。
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(77967790,1))
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_BATTLE)
		e2:SetCountLimit(1)
		e2:SetLabel(fid)
		e2:SetLabelObject(tc)
		e2:SetCondition(c77967790.descon)
		e2:SetOperation(c77967790.desop)
		e2:SetReset(RESET_PHASE+PHASE_BATTLE)
		-- 注册持续至本次战斗阶段结束的延时破坏效果e2
		Duel.RegisterEffect(e2,tp)
	end
end
-- 攻击限制生效条件：检查对象怪兽在本战斗阶段是否尚未进行过攻击宣言
function c77967790.atkcon2(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return tc:GetFlagEffect(77967791)==0
end
-- 攻击限制目标过滤：仅当目标怪兽不是该对象怪兽或场区标识不匹配时禁止攻击
function c77967790.atktg2(e,c)
	local tc=e:GetLabelObject()
	return c~=tc or c:GetFlagEffectLabel(77967790)~=e:GetLabel()
end
-- 对象怪兽攻击宣言时触发的回调：为其注册已攻击宣言的标识效果77967791
function c77967790.atkop2(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(77967791,RESET_PHASE+PHASE_BATTLE,0,1)
end
-- 战斗阶段结束时破坏的条件函数：检查对象怪兽标识一致且本回合攻击宣言次数为0
function c77967790.descon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return tc:GetFlagEffectLabel(77967790)==e:GetLabel() and tc:GetAttackAnnouncedCount()==0
end
-- 战斗阶段结束时破坏的处理函数：提示卡图并将未攻击的对象怪兽破坏
function c77967790.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 显示本卡的卡图提示以表明触发了破坏效果
	Duel.Hint(HINT_CARD,0,77967790)
	-- 将未进行攻击宣言的对象怪兽以效果破坏
	Duel.Destroy(tc,REASON_EFFECT)
end
