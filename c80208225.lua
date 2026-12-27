--星辰の刺毒
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以对方墓地的怪兽和魔法·陷阱卡各最多1张为对象才能发动。那些卡除外。那之后，以下效果可以适用。
-- ●「星辰的刺毒」以外的自己的墓地·除外状态的1张「星辰」卡回到卡组最下面。那之后，自己抽1张。
local s,id,o=GetID()
-- 初始化卡片效果：注册①发动效果（取对方墓地最多2张卡除外，并可选择回收自己墓地·除外区的「星辰」卡回卡组底后抽1张）
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以对方墓地的怪兽和魔法·陷阱卡各最多1张为对象才能发动。那些卡除外。那之后，以下效果可以适用。●「星辰的刺毒」以外的自己的墓地·除外状态的1张「星辰」卡回到卡组最下面。那之后，自己抽1张。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TODECK+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义组合校验函数fselect：限制选中的卡组中魔法·陷阱卡不超过1张且怪兽卡不超过1张
function s.fselect(g)
	return g:FilterCount(Card.IsType,nil,TYPE_SPELL+TYPE_TRAP)<=1 and g:FilterCount(Card.IsType,nil,TYPE_MONSTER)<=1
end
-- 定义回收过滤函数tdfilter：筛选「星辰的刺毒」以外、表侧除外或墓地中可返回卡组的「星辰」卡
function s.tdfilter(c)
	return c:IsSetCard(0x1c9) and not c:IsCode(id) and c:IsAbleToDeck()
		and c:IsFaceupEx()
end
-- 定义除外目标过滤函数rmfilter：筛选可被除外且可成为本效果对象的卡
function s.rmfilter(c,e)
	return c:IsAbleToRemove() and c:IsCanBeEffectTarget(e)
end
-- ①效果的target函数target：检查对方墓地是否存在可作为除外对象的卡，选择怪兽与魔陷各最多1张并设置为对象
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查对方墓地中是否存在至少1张满足rmfilter条件的卡
	if chk==0 then return Duel.GetMatchingGroupCount(s.rmfilter,tp,0,LOCATION_GRAVE,nil,e)>0 end
	-- 获取对方墓地中全部满足rmfilter条件的卡作为候选组g
	local g=Duel.GetMatchingGroup(s.rmfilter,tp,0,LOCATION_GRAVE,nil,e)
	-- 向玩家tp发送提示消息，要求选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local sg=g:SelectSubGroup(tp,s.fselect,false,1,2)
	-- 将选出的1～2张对方墓地卡sg设为本次连锁的对象
	Duel.SetTargetCard(sg)
	-- 登记CATEGORY_REMOVE操作信息，目标为所选对象卡片组sg及其数量
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,sg,#sg,0,0)
end
-- ①效果的operation函数activate：先除外仍保持联系的对方墓地对象卡，成功后可选择将1张自己的墓地·除外区「星辰」卡回卡组底并抽1张（【缺陷】第43行混合区域非取对象回收漏用aux.NecroValleyFilter）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取仍与连锁保持联系且不受王家长眠之谷影响的对方墓地对象卡片组rg
	local rg=Duel.GetTargetsRelateToChain():Filter(aux.NecroValleyFilter(),nil)
	if #rg==0 then return end
	-- 将对象卡片组rg以表侧表示除外，并判断是否至少成功除外了1张
	if Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)>0 then
		-- 【缺陷/YGO384】真实脚本缺陷：混合区域(LOCATION_GRAVE+LOCATION_REMOVED)非取对象结算将卡离墓，但直接传入s.tdfilter而未使用aux.NecroValleyFilter(s.tdfilter)过滤。由于王家长眠之谷disop仅在参数严格等于LOCATION_GRAVE时自动无效，导致王家长眠之谷生效期间仍能错误选择自己墓地的「星辰」卡回到卡组最下面并抽1张。正确写法应为：local dg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
		local dg=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
		-- 检查存在可回收的「星辰」卡且玩家tp当前可以抽1张卡
		if dg:GetCount()>0 and Duel.IsPlayerCanDraw(tp,1)
			-- 询问玩家tp是否适用后续回收并抽卡的效果
			and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否回收并抽卡？"
			-- 向玩家tp发送提示消息，要求选择要返回卡组的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
			local sg=dg:Select(tp,1,1,nil)
			local dtc=sg:GetFirst()
			if dtc then
				-- 插入处理中断(BreakEffect)，使除外与回收视为不同时处理
				Duel.BreakEffect()
				-- 为选中的回收卡sg显示被选择的动画提示
				Duel.HintSelection(sg)
				-- 将选中的卡dtc以效果送回卡组最下面(SEQ_DECKBOTTOM)，并确认其已回到卡组或额外卡组
				if Duel.SendtoDeck(dtc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0 and dtc:IsLocation(LOCATION_DECK+LOCATION_EXTRA) then
					-- 插入处理中断(BreakEffect)，使回卡组底与抽卡视为不同时处理
					Duel.BreakEffect()
					-- 让玩家tp以效果抽1张卡
					Duel.Draw(tp,1,REASON_EFFECT)
				end
			end
		end
	end
end
