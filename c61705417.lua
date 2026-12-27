--墓荒らし
-- 效果：
-- 选择对方墓地的1张魔法卡，直到回合结束时可以作为自己的手卡使用。使用那张魔法卡的场合，受到2000分伤害。
function c61705417.initial_effect(c)
	-- 选择对方墓地的1张魔法卡，直到回合结束时可以作为自己的手卡使用。使用那张魔法卡的场合，受到2000分伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c61705417.target)
	e1:SetOperation(c61705417.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：检查对方墓地的卡是否为可加入手卡的魔法卡。
function c61705417.filter(c)
	return c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- 发动时的对象选择与操作信息设置函数。
function c61705417.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_GRAVE) and c61705417.filter(chkc) end
	-- 检查对方墓地是否存在可作为对象的魔法卡。
	if chk==0 then return Duel.IsExistingTarget(c61705417.filter,tp,0,LOCATION_GRAVE,1,nil) end
	-- 提示玩家选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家选择对方墓地1张魔法卡作为对象。
	local g=Duel.SelectTarget(tp,c61705417.filter,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 设置操作信息：预计将目标魔法卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 效果处理函数：将对方墓地的魔法卡加入自己手卡并展示，打上标识，同时注册回合结束时送墓以及使用后造成2000伤害的延迟效果。
function c61705417.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的对方墓地魔法卡对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果将目标魔法卡加入自己（tp）手卡。
		Duel.SendtoHand(tc,tp,REASON_EFFECT)
		-- 向对方展示该魔法卡。
		Duel.ConfirmCards(1-tp,tc)
		tc:RegisterFlagEffect(61705417,RESET_EVENT+0x5c0000+RESET_PHASE+PHASE_END,0,1)
		-- 注册回合结束时将该魔法卡送回墓地的延迟连续效果（若仍在自己这边控制且带有本卡标识）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetCondition(c61705417.tgcon)
		e1:SetOperation(c61705417.tgop)
		e1:SetLabelObject(tc)
		-- 静态分析诊断（YGO334，Warning）：真实误写缺陷。e1 随后经 Duel.RegisterEffect(e1,tp) 注册为全局效果，全局效果只响应 RESET_PHASE / RESET_CHAIN，此处的 RESET_EVENT+0x5c0000 显然是从上方 tc:RegisterFlagEffect(...) 复制粘贴残留，会被引擎忽略；虽不影响回合结束正常重置，但应清理为 RESET_PHASE+PHASE_END。
		e1:SetReset(RESET_EVENT+0x5c0000+RESET_PHASE+PHASE_END)
		-- 将回合结束送墓的延迟效果 e1 注册为影响自己的全局效果。
		Duel.RegisterEffect(e1,tp)
		-- 注册监听该魔法卡发动（EVENT_CHAINING）的延迟效果，发动时为其挂上临时标识61705418并自我重置。
		local e3=Effect.CreateEffect(e:GetHandler())
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e3:SetCode(EVENT_CHAINING)
		e3:SetCondition(c61705417.actcon)
		e3:SetOperation(c61705417.actop)
		e3:SetLabelObject(tc)
		e3:SetReset(RESET_PHASE+PHASE_END)
		-- 将监听发动的延迟效果 e3 注册为影响自己的全局效果。
		Duel.RegisterEffect(e3,tp)
		-- 使用那张魔法卡的场合，受到2000分伤害（注册在对应连锁处理结束时触发的伤害效果 e4）。
		local e4=Effect.CreateEffect(e:GetHandler())
		e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e4:SetCode(EVENT_CHAIN_SOLVED)
		e4:SetCondition(c61705417.damcon)
		e4:SetOperation(c61705417.damop)
		e4:SetLabelObject(tc)
		e4:SetReset(RESET_PHASE+PHASE_END)
		-- 将造成伤害的延迟效果 e4 注册为影响自己的全局效果。
		Duel.RegisterEffect(e4,tp)
	end
end
-- 回合结束送墓的条件函数：检查该卡当前控制者是否仍不同于原持有者且仍带有标识61705417。
function c61705417.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return tc:GetControler()~=tc:GetOwner() and tc:GetFlagEffect(61705417)~=0
end
-- 回合结束送墓的处理函数：将该魔法卡以效果送去墓地。
function c61705417.tgop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 将保存在 LabelObject 中的该魔法卡送去墓地。
	Duel.SendtoGrave(tc,REASON_EFFECT)
end
-- 监听发动的条件函数：检查是否为自己发动了带有标识61705417的那张魔法卡。
function c61705417.actcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==tp and re:GetHandler()==e:GetLabelObject() and re:GetHandler():GetFlagEffect(61705417)~=0
end
-- 监听发动的处理函数：为该魔法卡注册连锁期间有效的标识61705418，并重置自身效果。
function c61705417.actop(e,tp,eg,ep,ev,re,r,rp)
	re:GetHandler():RegisterFlagEffect(61705418,RESET_CHAIN,0,1)
	e:Reset()
end
-- 伤害处理的条件函数：检查是否为自己刚发动并带有标识61705418的那张魔法卡连锁处理完毕。
function c61705417.damcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==tp and re:GetHandler()==e:GetLabelObject() and re:GetHandler():GetFlagEffect(61705418)~=0
end
-- 伤害处理的执行函数：清除标识61705418，给予自己2000点效果伤害，并重置自身效果。
function c61705417.damop(e,tp,eg,ep,ev,re,r,rp)
	re:GetHandler():ResetFlagEffect(61705418)
	-- 给予发动「盗墓者」的玩家（tp）2000点效果伤害。
	Duel.Damage(tp,2000,REASON_EFFECT)
	e:Reset()
end
