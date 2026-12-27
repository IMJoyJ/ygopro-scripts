--ONeサンダー
-- 效果：
-- 这张卡召唤成功时，可以选择「雷电姐姐」以外的自己墓地1只雷族·光属性·4星·攻击力1600以下的怪兽从游戏中除外。这个回合的结束阶段时那张卡加入手卡。
function c57019473.initial_effect(c)
	-- 这张卡召唤成功时，可以选择「雷电姐姐」以外的自己墓地1只雷族·光属性·4星·攻击力1600以下的怪兽从游戏中除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(57019473,0))  --"除外"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c57019473.rmtg)
	e1:SetOperation(c57019473.rmop)
	c:RegisterEffect(e1)
end
-- 筛选可除外的墓地怪兽：雷族、光属性、4星、卡名不是「雷电姐姐」（57019473）、攻击力1600以下且可以被除外
function c57019473.filter(c)
	return c:IsRace(RACE_THUNDER) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsLevel(4)
		and not c:IsCode(57019473) and c:IsAttackBelow(1600) and c:IsAbleToRemove()
end
-- 取对象与发动检测函数：检查自己墓地是否存在符合条件的怪兽，选择1只作为对象并登记操作信息（第24行误传 HINTMSG_REMOVE 存在严重缺陷）
function c57019473.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c57019473.filter(chkc) end
	-- 发动可行性检查（chk==0）：确认自己墓地存在至少1只符合 filter 条件且可成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(c57019473.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向己方发送选择提示“请选择要除外的卡”（HINTMSG_REMOVE）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让己方从自己墓地选择1只符合条件的怪兽作为本效果的取对象目标
	local g=Duel.SelectTarget(tp,c57019473.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 【真缺陷/YGO101】Duel.SetOperationInfo 第2个参数应传入分类常量 CATEGORY_REMOVE（0x4），此处误传了提示常量 HINTMSG_REMOVE（503=0x1F7）；按 constant.lua 位掩码 0x1F7=0x1|0x2|0x4|0x10|0x20|0x40|0x80|0x100，引擎会将其同时误登记为包含破坏、解放、除外、回卡组、送墓、堆墓、丢己方手卡和召唤等分类，导致星尘龙等检测 OperationInfo 分类的效果严重误判，应改为 CATEGORY_REMOVE
	Duel.SetOperationInfo(0,HINTMSG_REMOVE,g,1,0,0)  --"请选择要除外的卡"
end
-- 效果处理函数：若目标卡仍与效果有联系且将其表侧除外成功，则给被除外的该卡注册本回合结束阶段加入手卡的辅助效果
function c57019473.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时选定的第1个对象卡
	local tc=Duel.GetFirstTarget()
	-- 确认对象卡仍与效果有联系，并将其以表侧表示按效果原因除外且实际除外数量大于0
	if tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 then
		-- 这个回合的结束阶段时那张卡加入手卡。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetRange(LOCATION_REMOVED)
		e1:SetCountLimit(1)
		e1:SetOperation(c57019473.thop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 结束阶段触发的处理函数：将被除外的该卡加入持有者手卡并给对方确认（不入连锁，即使「雷电姐姐」离场也照常适用）
function c57019473.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 将承载此效果的被除外卡片（e:GetHandler()）按效果原因加入其持有者手卡
	Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
	-- 向对方玩家展示确认刚加入手卡的这张卡
	Duel.ConfirmCards(1-tp,e:GetHandler())
end
