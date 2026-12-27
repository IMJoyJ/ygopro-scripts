--デルタフライ
-- 效果：
-- ①：1回合1次，以这张卡以外的自己场上1只表侧表示怪兽为对象才能发动。那只自己怪兽的等级上升1星。
function c57568840.initial_effect(c)
	-- ①：1回合1次，以这张卡以外的自己场上1只表侧表示怪兽为对象才能发动。那只自己怪兽的等级上升1星。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(57568840,0))  --"等级上升"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c57568840.lvtg)
	e1:SetOperation(c57568840.lvop)
	c:RegisterEffect(e1)
end
-- 过滤函数：检查目标卡是否为表侧表示且等级在0以上（排除无等级的超量/连接怪兽）。
function c57568840.filter(c)
	return c:IsFaceup() and c:IsLevelAbove(0)
end
-- 效果目标函数：校验转移对象（chkc）、检查发动条件，并让操作者选择1只除自身外的自己场上表侧表示怪兽作为对象。
function c57568840.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 / YGO304】对象转移校验缺少自身排除（chkc~=e:GetHandler()），与下方 IsExistingTarget/SelectTarget 排除自身及卡文「这张卡以外」不一致；暗迁士等转移对象效果可能将对象转移至三角蜻蜓龙自身。应改为：if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=e:GetHandler() and c57568840.filter(chkc) end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c57568840.filter(chkc) end
	-- 发动条件检查（chk==0）：确认自己怪兽区域是否存在至少1只除这张卡以外、满足 filter 条件的表侧表示怪兽可以成为对象。
	if chk==0 then return Duel.IsExistingTarget(c57568840.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向操作者发送选择提示信息：请选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让操作者在自己怪兽区域选择1只除这张卡以外、满足 filter 条件的怪兽作为效果对象。
	Duel.SelectTarget(tp,c57568840.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 效果处理函数：确认目标怪兽仍与本效果有联系且为表侧表示时，使其等级永久上升1星。
function c57568840.lvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 那只自己怪兽的等级上升1星（只要该怪兽留在场上且保持表侧表示则持续生效，离场或里侧表示时重置）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
