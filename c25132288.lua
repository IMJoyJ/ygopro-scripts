--ライトエンド・ドラゴン
-- 效果：
-- 调整＋调整以外的光属性怪兽1只以上
-- 这张卡进行战斗的场合，怪兽的攻击宣言时才能发动。这张卡的攻击力·守备力下降500，和这张卡进行战斗的对方怪兽的攻击力·守备力直到结束阶段时下降1500。
function c25132288.initial_effect(c)
	-- 定义同调召唤素材条件：1只任意调整怪兽＋1只以上调整以外的光属性怪兽。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsAttribute,ATTRIBUTE_LIGHT),1)
	c:EnableReviveLimit()
	-- 这张卡进行战斗的场合，怪兽的攻击宣言时才能发动。这张卡的攻击力·守备力下降500，和这张卡进行战斗的对方怪兽的攻击力·守备力直到结束阶段时下降1500。（注：脚本处理自身降攻守500的e1/e2存在YGO102矛盾配置缺陷，见id=7说明。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(25132288,0))  --"攻守下降"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c25132288.condition)
	e1:SetTarget(c25132288.target)
	e1:SetOperation(c25132288.operation)
	c:RegisterEffect(e1)
end
-- 发动条件condition：取得与这张卡战斗的怪兽tc并暂存到LabelObject，确认tc存在且表侧表示，且自身攻击力与守备力均不低于500。
function c25132288.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetBattleTarget()
	e:SetLabelObject(tc)
	return tc and c:GetAttack()>=500 and c:GetDefense()>=500 and tc:IsFaceup()
end
-- 目标函数target：无条件返回true，并将战斗对象怪兽tc与当前效果e建立关联（CreateEffectRelation，不取对象）。
function c25132288.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	e:GetLabelObject():CreateEffectRelation(e)
end
-- 处理函数operation：确认自身与e关联、表侧且攻守均>=500后，先给自身注册永久下降500攻守的e1/e2（注：e1/e2同时设置RESET_DISABLE与EFFECT_FLAG_CANNOT_DISABLE，二者矛盾）；若自身未受EFFECT_REVERSE_UPDATE（天邪鬼反转）影响且tc仍关联且表侧，再给tc注册直到回合结束下降1500攻守的e3/e4。
function c25132288.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	if c:IsRelateToEffect(e) and c:IsFaceup() and c:GetAttack()>=500 and c:GetDefense()>=500 then
		-- 这张卡的攻击力·守备力下降500（注：e1/e2同时设置了RESET_DISABLE与EFFECT_FLAG_CANNOT_DISABLE，二者矛盾，按ocgcore源码EFFECT_FLAG_CANNOT_DISABLE无法阻止RESET_DISABLE在被无效时清除该效果）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实缺陷 / YGO102】e1（及其Clone得到的e2）同时设置了RESET_DISABLE（第35行）与EFFECT_FLAG_CANNOT_DISABLE（第37行），二者自相矛盾。查阅 ocgcore/card.cpp:1750,2167-2172 与 effect.cpp:629-640 可知，effect::reset 处理 RESET_EVENT 时根本不检查 EFFECT_FLAG_CANNOT_DISABLE，只要 owner==handler 且含有 RESET_DISABLE，本卡进入 STATUS_DISABLED（如被无限泡影/效果遮蒙者/技能抽取无效）时该效果仍会被直接移除；结合官方 OCG FAQ 18191 通则（自身效果改变自身攻守在自身被无效后失去适用并恢复，临时无效结束后也不回弹），此处应保留 RESET_DISABLE 并移除冗余且冲突的 EFFECT_FLAG_CANNOT_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(-500)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		c:RegisterEffect(e2)
		if tc:IsRelateToEffect(e) and tc:IsFaceup() and not c:IsHasEffect(EFFECT_REVERSE_UPDATE) then
			-- 和这张卡进行战斗的对方怪兽的攻击力·守备力直到结束阶段时下降1500。（官方裁定已于2014年7月10日将「结束阶段时」读取为「直到回合结束时」。）
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			e3:SetCode(EFFECT_UPDATE_ATTACK)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetValue(-1500)
			tc:RegisterEffect(e3)
			local e4=e3:Clone()
			e4:SetCode(EFFECT_UPDATE_DEFENSE)
			tc:RegisterEffect(e4)
		end
	end
end
