--粛声なる威光
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己·对方的主要阶段，可以从以下效果选择1个发动。
-- ●从自己的手卡·墓地让1只战士族·龙族而光属性的仪式怪兽或者1张仪式魔法卡回到卡组，从卡组选1只「肃声」怪兽加入手卡或特殊召唤。
-- ●以最多有自己场上的战士族·龙族而光属性的仪式怪兽数量的对方场上的卡为对象才能发动。那些卡和这张卡破坏。
local s,id,o=GetID()
-- 注册永续陷阱的发动效果以及主要阶段二选一的两个诱发即时效果①
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：自己·对方的主要阶段，可以从以下效果选择1个发动。●从自己的手卡·墓地让1只战士族·龙族而光属性的仪式怪兽或者1张仪式魔法卡回到卡组，从卡组选1只「肃声」怪兽加入手卡或特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"从卡组加入手卡或特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e2:SetCondition(s.condition)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
	-- ●以最多有自己场上的战士族·龙族而光属性的仪式怪兽数量的对方场上的卡为对象才能发动。那些卡和这张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"这张卡和对方的卡破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 【脚本缺陷/YGO323】在同一线性代码块中重复调用了 e3:SetRange(LOCATION_SZONE)（第31行已设置）；ocgcore 中 SetRange 会直接覆盖前值，此处值相同属复制粘贴遗留的冗余代码，虽不影响实际运行逻辑但应删除第33行
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e3:SetCondition(s.condition)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- 检查当前是否处于自己或对方的主要阶段1或主要阶段2
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前阶段是否为主要阶段1或主要阶段2
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- 筛选卡组中可加入手卡或（有空位时）特殊召唤的「肃声」怪兽
function s.dfilter(c,e,tp,ft)
	return c:IsSetCard(0x1a6) and c:IsType(TYPE_MONSTER) and (c:IsAbleToHand() or (ft>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)))
end
-- 筛选可返回卡组的光属性战士族·龙族仪式怪兽或仪式魔法卡
function s.tdfilter(c)
	return c:IsAbleToDeck() and c:IsType(TYPE_RITUAL) and ((c:IsRace(RACE_WARRIOR+RACE_DRAGON) and c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_LIGHT)) or c:IsType(TYPE_SPELL))
end
-- ①第一个选项的发动检查：己方卡组有满足条件的「肃声」怪兽且手卡·墓地有可回卡组的指定卡
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取己方主要怪兽区的可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检查己方卡组是否存在可加入手卡或特殊召唤的「肃声」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.dfilter,tp,LOCATION_DECK,0,1,nil,e,tp,ft)
		-- 检查己方墓地·手卡是否存在可返回卡组的指定仪式怪兽或仪式魔法卡
		and Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_HAND,0,1,nil) end
end
-- ①第一个选项的处理：选卡回卡组洗切后，从卡组检索或特召1只「肃声」怪兽
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 提示己方玩家选择要返回卡组的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从己方墓地·手卡选择1张满足条件（且受王家长眠之谷限制）的卡片
	local g1=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_HAND,0,1,1,nil)
	local tc1=g1:GetFirst()
	if not tc1 then return end
	if tc1:IsLocation(LOCATION_HAND) then
		-- 若所选卡来自手卡，向对方展示确认
		Duel.ConfirmCards(1-tp,tc1)
	end
	if tc1:IsLocation(LOCATION_GRAVE) then
		-- 若所选卡来自墓地，向双方高亮提示所选卡片
		Duel.HintSelection(g1)
	end
	-- 将该卡返回持有者卡组并洗切，若成功返回则继续后续处理
	if Duel.SendtoDeck(tc1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then
		-- 重新获取己方主要怪兽区的可用空位数
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		-- 提示己方玩家选择要从卡组操作的卡片
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		-- 从己方卡组选择1只满足条件的「肃声」怪兽
		local g=Duel.SelectMatchingCard(tp,s.dfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,ft)
		local tc=g:GetFirst()
		if tc then
			if ft>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
				-- 若有空位且该怪兽可特召，在不能回手或玩家选择特殊召唤选项时执行特召
				and (not tc:IsAbleToHand() or Duel.SelectOption(tp,1190,1152)==1) then
				-- 将该「肃声」怪兽表侧表示特殊召唤到自己场上
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
			else
				-- 否则将该「肃声」怪兽加入自己手卡
				Duel.SendtoHand(tc,nil,REASON_EFFECT)
				-- 将加入手卡的「肃声」怪兽向对方展示确认
				Duel.ConfirmCards(1-tp,tc)
			end
		end
	end
end
-- 筛选己方场上表侧表示的光属性战士族·龙族仪式怪兽
function s.desfilters(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsType(TYPE_RITUAL) and c:IsRace(RACE_WARRIOR+RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_LIGHT)
end
-- ①第二个选项的对象校验与发动检查：己方场上有指定仪式怪兽且对方场上有可成为对象的卡
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 检查己方主要怪兽区是否存在满足条件的仪式怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilters,tp,LOCATION_MZONE,0,1,nil)
		-- 检查对方场上是否存在至少1张可成为对象的卡
		and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 统计己方主要怪兽区满足条件的仪式怪兽数量（此处误排除了 e:GetHandler()，因本卡为陷阱在魔陷区故无实际影响）
	local ct=Duel.GetMatchingGroupCount(s.desfilters,tp,LOCATION_MZONE,0,e:GetHandler())
	-- 提示己方玩家选择要破坏的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从对方场上选择1张至最多为上述数量的卡片作为破坏对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,ct,nil)
	-- 声明破坏操作信息（仅计入了对象卡数量 g:GetCount()，未计入自身这张卡）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ①第二个选项的处理：将仍与效果保持联系的对象卡与这张卡一同破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁发动时选定的所有对象卡
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local g=tg:Filter(Card.IsRelateToEffect,nil,e)
	if g:GetCount()>0 then
		g:AddCard(e:GetHandler())
		-- 将对象卡组与本卡一同以效果原因破坏
		Duel.Destroy(g,REASON_EFFECT)
	end
end
