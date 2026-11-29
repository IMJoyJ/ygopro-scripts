--属性反発作用
local s,id,o=GetID()
-- 卡片初始化函数，注册速攻魔法卡发动效果 e1（取对象、可在伤害步骤发动，卡名1回合1张）。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以对方场上1只从额外卡组特殊召唤的表侧表示怪兽为对象才能发动（伤害步骤也可发动；连锁4以降发动的场合，对方不能对应这张卡的发动把效果发动）。从自己的手卡·卡组·场上（表侧表示）把1只原本攻击力高于0的不死族或暗属性怪兽送去墓地，作为对象的怪兽的攻击力下降那只怪兽的原本攻击力数值。作为对象的怪兽是光属性的场合，再把那个效果无效。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DISABLE+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP,TIMING_DAMAGE_STEP+TIMINGS_CHECK_MONSTER)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	-- 设置伤害步骤发动条件限制（在伤害步骤中只能在伤害计算前发动）。
	e1:SetCondition(aux.dscon)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数，筛选场上表侧表示且从额外卡组召唤的怪兽。
function s.filter(c)
	return c:IsFaceup() and c:IsSummonLocation(LOCATION_EXTRA)
end
-- 过滤函数，筛选表侧表示（含手卡·卡组）的不死族或暗属性、可送去墓地且原本攻击力大于0的怪兽。
function s.tgfilter(c)
	return c:IsFaceupEx() and (c:IsRace(RACE_ZOMBIE) or c:IsAttribute(ATTRIBUTE_DARK)) and c:IsAbleToGrave()
		-- 检查卡片是否满足状态校验且原本攻击力大于0。
		and aux.covcheck(c) and c:GetTextAttack()>0
end
-- 发动效果的对象与合法性检查函数，确认对方场上存在目标怪兽且自己手卡·卡组·场上存在可送去墓地的怪兽。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.filter(chkc) end
	-- 发动前检查对方怪兽区是否存在满足 s.filter 的可取对象怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,0,LOCATION_MZONE,1,nil)
		-- 检查自己手卡·卡组·怪兽区是否存在满足 s.tgfilter 的怪兽。
		and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_MZONE,0,1,nil) end
	-- 向自己发送提示消息，提示选择表侧表示的卡作为对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从对方怪兽区选择1只满足条件的怪兽作为效果对象。
	Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 判断当前已有连锁数是否大于2（即连锁4及以上）且为魔法卡发动并经过代价/对象检查。
	if Duel.GetCurrentChain()>2 and e:IsHasType(EFFECT_TYPE_ACTIVATE) and e:IsCostChecked() then
		-- 设置连锁限制，限制只有发动方玩家能继续连锁（对方不能对应发动效果）。
		Duel.SetChainLimit(s.chainlm)
	end
	-- 设置操作信息，向引擎声明将把1张自己手卡·卡组·怪兽区的卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_MZONE)
end
-- 连锁限制回调函数，仅允许效果发动方自身玩家进行连锁。
function s.chainlm(e,rp,tp)
	return tp==rp
end
-- 效果处理函数，将1只满足条件的怪兽送去墓地，并降低对象怪兽攻击力，若为光属性则追加无效其效果。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的唯一目标怪兽。
	local tc=Duel.GetFirstTarget()
	-- 向自己发送提示消息，提示选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡·卡组·怪兽区选择1张满足 s.tgfilter 的卡。
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的卡送去墓地，并确认其确实进入墓地。
		if Duel.SendtoGrave(g,REASON_EFFECT)>0 and g:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE) then
			if tc:IsRelateToChain() and tc:IsFaceup() then
				local atk=g:GetFirst():GetTextAttack()
				-- 作为对象的怪兽的攻击力下降送去墓地的那只怪兽的原本攻击力数值。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_UPDATE_ATTACK)
				e1:SetValue(-atk)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1)
				-- 判断对象怪兽是否为光属性、未被无效的表侧效果怪兽且未受到攻守增减反转效果影响。
				if tc:IsAttribute(ATTRIBUTE_LIGHT) and aux.NegateMonsterFilter(tc) and not tc:IsHasEffect(EFFECT_REVERSE_UPDATE)
					and tc:IsCanBeDisabledByEffect(e) then
					-- 使与对象怪兽相关的当前连锁效果一并无效化。
					Duel.NegateRelatedChain(tc,RESET_TURN_SET)
					-- 作为对象的光属性怪兽的永续效果无效化（离场或变成里侧表示时重置）。
					local e2=Effect.CreateEffect(e:GetHandler())
					e2:SetType(EFFECT_TYPE_SINGLE)
					e2:SetCode(EFFECT_DISABLE)
					e2:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e2)
					-- 作为对象的光属性怪兽的发动效果与诱发效果无效化（变成里侧表示或离场时重置）。
					local e3=Effect.CreateEffect(e:GetHandler())
					e3:SetType(EFFECT_TYPE_SINGLE)
					e3:SetCode(EFFECT_DISABLE_EFFECT)
					e3:SetValue(RESET_TURN_SET)
					e3:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e3)
				end
			end
		end
	end
end
