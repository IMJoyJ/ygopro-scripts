--ディープ・ダイバー
-- 效果：
-- 这张卡被战斗破坏送去墓地的场合，战斗阶段结束时从卡组选择1张怪兽卡，放在卡组最上面。
function c17559367.initial_effect(c)
	-- 这张卡被战斗破坏送去墓地的场合，战斗阶段结束时从卡组选择1张怪兽卡，放在卡组最上面。（注册被战斗破坏时触发的连续型辅助效果，用于在满足条件时登记阶段结束效果）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	-- [静态诊断YGO344-确认真实边界缺陷] 该延迟登记器 e1 为 SINGLE+CONTINUOUS 的 EVENT_BATTLE_DESTROYED 辅助效果，未设置 EFFECT_FLAG_CANNOT_DISABLE。按 ocgcore/effect.cpp:353，若本卡在触发该事件时处于 STATUS_DISABLED 状态（如先受墓地无效效果影响，或按必发诱发效果应照常发动再被无效处理），regop 会被直接跳过，导致战斗阶段结束时的效果漏注册；应补充 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetOperation(c17559367.regop)
	c:RegisterEffect(e1)
end
-- 被战斗破坏时的连续型登记回调函数：确认本卡当前在墓地且破坏原因为战斗破坏时，给本卡动态注册战斗阶段结束时必发的诱发效果。
function c17559367.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_GRAVE) and c:IsReason(REASON_BATTLE) then
		-- 战斗阶段结束时从卡组选择1张怪兽卡，放在卡组最上面。（在墓地注册战斗阶段结束时触发的必发诱发效果，1回合限1次，离场或本回合结束重置）
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(17559367,0))  --"检索"
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
		e1:SetRange(LOCATION_GRAVE)
		e1:SetCode(EVENT_PHASE+PHASE_BATTLE)
		e1:SetCountLimit(1)
		e1:SetOperation(c17559367.operation)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
		c:RegisterEffect(e1)
	end
end
-- 效果处理函数：提示玩家从自己卡组选择1张怪兽卡，洗切卡组后将其置顶并给双方确认。
function c17559367.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向操作玩家发送选择提示信息：“请选择放置在卡组最上方的怪兽卡”。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(17559367,1))  --"请选择放置在卡组最上方的怪兽卡"
	-- 让操作玩家从自己卡组选择1张怪兽卡。
	local g=Duel.SelectMatchingCard(tp,Card.IsType,tp,LOCATION_DECK,0,1,1,nil,TYPE_MONSTER)
	local tc=g:GetFirst()
	if tc then
		-- 洗切操作玩家的卡组。
		Duel.ShuffleDeck(tp)
		-- 将所选怪兽卡移动到卡组最上面。
		Duel.MoveSequence(tc,SEQ_DECKTOP)
		-- 将卡组最上面的1张卡给双方确认。
		Duel.ConfirmDecktop(tp,1)
	end
end
