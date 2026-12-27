--鬼神 朱沙之王
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡同调召唤的场合，从自己墓地把陷阱卡任意数量除外才能发动。那个数量的场上的卡除外。
-- ②：自己·对方的结束阶段，以自己的墓地·除外状态的最多2张「艮神鬼」怪兽·陷阱卡为对象才能发动。那些卡各加入手卡或在自己场上盖放。以2张卡为对象发动的场合，再让这张卡回到额外卡组。
local s,id,o=GetID()
-- 初始化卡片效果：注册同调召唤手续、苏生限制、①同调召唤时除外场上卡效果及②结束阶段回收/盖放「艮神鬼」卡效果
function s.initial_effect(c)
	-- 设置同调召唤手续：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡同调召唤的场合，从自己墓地把陷阱卡任意数量除外才能发动。那个数量的场上的卡除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"破坏"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.rmcon)
	e1:SetCost(s.rmcost)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己·对方的结束阶段，以自己的墓地·除外状态的最多2张「艮神鬼」怪兽·陷阱卡为对象才能发动。那些卡各加入手卡或在自己场上盖放。以2张卡为对象发动的场合，再让这张卡回到额外卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回收"
	e2:SetCategory(CATEGORY_SSET+CATEGORY_MSET+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_TOEXTRA)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
-- 发动条件函数：检查这张卡是否是以同调召唤的方式特殊召唤成功的
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- cost过滤函数：检查卡片是否为可以作为代价除外的陷阱卡
function s.cfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsAbleToRemoveAsCost()
end
-- 代价函数：检查并从自己墓地把任意数量（上限为场上可除外的卡数）的陷阱卡除外，将除外的数量存入Label供后续处理
function s.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计双方场上当前可以被除外的卡片总数作为除外数量的上限
	local ct=Duel.GetMatchingGroupCount(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 发动可行性检查：确认自己墓地存在至少1张可作为代价除外的陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家显示提示信息“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1张至ct张（场上可除外卡数）可作为代价除外的陷阱卡
	local sg=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_GRAVE,0,1,ct,nil)
	-- 将所选的陷阱卡表侧表示除外作为发动代价
	Duel.Remove(sg,POS_FACEUP,REASON_COST)
	e:SetLabel(sg:GetCount())
end
-- 目标函数：发动检查时确认已支付cost且双方场上至少存在1张可除外的卡
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 确认双方场上存在至少1张可以被除外的卡
		and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 获取双方场上所有可以被除外的卡作为预计操作对象组
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 向系统登记除外操作信息：预计从场上除外与cost除外陷阱数量相同的卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,e:GetLabel(),0,0)
end
-- 效果处理函数：若双方场上可除外的卡数仍不少于cost除外的数量，则让玩家从中选择恰好该数量的卡并表侧除外
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabel()
	-- 若双方场上当前可除外的卡数小于需要除外的数量ct，则不进行处理直接返回
	if Duel.GetMatchingGroupCount(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)<ct then return end
	-- 向自己玩家显示提示信息“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从双方场上选择恰好ct张可以被除外的卡
	local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,ct,ct,nil)
	if #sg>0 then
		-- 在场上高亮显示玩家选定即将除外的卡
		Duel.HintSelection(sg)
		-- 将选定的场上卡片以表侧表示按效果除外
		Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
	end
end
-- 取对象过滤函数：检查卡片是否为表侧表示或墓地的「艮神鬼」怪兽·陷阱卡，且能够加入手卡或在自己场上盖放
function s.tgfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsSetCard(0x1e4) and c:IsType(TYPE_MONSTER+TYPE_TRAP)
		and (c:IsAbleToHand() or s.setfilter(c,e,tp))
end
-- 盖放过滤函数：检查怪兽能否里侧特殊召唤到自己怪兽区（需有空位），或陷阱卡能否在自己场上盖放
function s.setfilter(c,e,tp)
	-- 【潜在缺陷/YGO311】检查怪兽能否里侧特召到有空位的自己怪兽区；此处表示形式误用了POS_FACEDOWN（含废弃保留态POS_FACEDOWN_ATTACK），若存在仅禁止里侧守备特召的效果时会误判为可盖放特召，应与第115、161行实际特召一致改用POS_FACEDOWN_DEFENSE
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		or c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- 分类判断辅助函数：检查卡片是否为位于墓地的怪兽卡（用于补全CATEGORY_GRAVE_SPSUMMON分类）
function s.cspfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsLocation(LOCATION_GRAVE)
end
-- 目标函数：检查并选择自己墓地·除外状态的1～2张「艮神鬼」怪兽·陷阱卡为对象（仅当自身能回额外卡组时上限才为2），并按所选卡动态更新效果Category及操作信息
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.tgfilter(chkc,e,tp) end
	-- 发动可行性检查：确认自己墓地·除外状态存在至少1张符合条件的「艮神鬼」怪兽或陷阱卡可成为对象
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	local ct=1
	if c:IsAbleToExtra() then ct=2 end
	-- 向自己玩家显示提示信息“请选择要操作的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	-- 让玩家从自己墓地·除外状态选择1至ct张（1或2张）符合条件的卡作为效果对象
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,ct,nil,e,tp)
	if g:GetCount()==2 then
		e:SetLabel(1)
		-- 选择2张对象时，向系统登记让这张卡回到额外卡组的操作信息
		Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,c,1,0,0)
	else
		e:SetLabel(0)
	end
	local cat=0
	if g:IsExists(Card.IsType,1,nil,TYPE_MONSTER) then cat=cat|CATEGORY_SPECIAL_SUMMON|CATEGORY_MSET end
	if g:IsExists(Card.IsType,1,nil,TYPE_TRAP) then cat=cat|CATEGORY_SSET end
	if g:IsExists(s.cspfilter,1,nil) then cat=cat|CATEGORY_GRAVE_SPSUMMON end
	if g:GetCount()>=2 then cat=cat|CATEGORY_TOEXTRA end
	e:SetCategory(cat)
	local gg=g:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	if gg:GetCount()>0 then
		-- 对象中包含墓地的卡时，向系统登记离开墓地的操作信息（用于王家长眠之谷等检测）
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,gg,gg:GetCount(),0,0)
	end
end
-- 效果处理函数：过滤仍与连锁相关且不受王家长眠之谷影响的卡，1张时由玩家二选一加入手卡或盖放，2张时由玩家自行勾选要盖放的卡（兼顾青眼精灵龙与格子上限），其余加入手卡；若发动时选了2张对象且处理过卡则再将自身返回额外卡组
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中仍保持关联的所有目标卡
	local g=Duel.GetTargetsRelateToChain()
	-- 检查目标卡是否受到王家长眠之谷影响，若受影响且本效果可被无效则终止处理
	if aux.NecroValleyNegateCheck(g) then return end
	-- 过滤掉受王家长眠之谷影响而无法操作的卡片，得到实际可处理的卡片组sg
	local sg=g:Filter(aux.NecroValleyFilter(),nil)
	if sg:GetCount()==1 then
		local tc=sg:GetFirst()
		local set=s.setfilter(tc,e,tp)
		if tc:IsAbleToHand()
			-- 该卡既能加入手卡又能盖放时，让玩家在“加入手卡”(1190)与“盖放”(1153)之间二选一；若不能盖放则直接走加入手卡分支
			and (not set or Duel.SelectOption(tp,1190,1153)==0) then
			-- 将目标卡按效果加入持有者手卡
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			-- 向对方展示加入手卡的卡片
			Duel.ConfirmCards(1-tp,tc)
		elseif set then
			if tc:IsType(TYPE_MONSTER) then
				-- 将目标怪兽以里侧守备表示特殊召唤到自己场上
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
				-- 向对方确认里侧守备特殊召唤的怪兽
				Duel.ConfirmCards(1-tp,tc)
			else
				-- 将目标陷阱卡盖放到自己的魔法与陷阱区域
				Duel.SSet(tp,tc)
			end
		end
	elseif sg:GetCount()==2 then
		local tg=sg:Filter(s.setfilter,nil,e,tp)
		local setg=Group.CreateGroup()
		if tg:GetCount()>0 then
			local selg=Group.CreateGroup()
			-- 向自己玩家显示提示信息“请选择要盖放的卡”
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
			while true do
				local mct=selg:FilterCount(Card.IsType,nil,TYPE_MONSTER)
				local tct=selg:FilterCount(Card.IsType,nil,TYPE_TRAP)
				local finish=true
				if mct>0 then
					-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
					if Duel.IsPlayerAffectedByEffect(tp,59822133) and mct>1 or mct>Duel.GetLocationCount(tp,LOCATION_MZONE) then
						finish=false
					end
				end
				-- 若选定要盖放的陷阱卡数量超过自己魔法与陷阱区域的可用空位数，则不允许结束选择
				if tct>0 and tct>Duel.GetLocationCount(tp,LOCATION_SZONE) then
					finish=false
				end
				local tmg=tg:Clone()
				tmg:Sub(selg)
				local tc=tmg:SelectUnselect(selg,tp,finish,false,1,tg:GetCount())
				if not tc then
					setg:Merge(selg)
					break
				end
				if selg:IsContains(tc) then
					selg:RemoveCard(tc)
				else
					selg:AddCard(tc)
				end
			end
		end
		local thg=sg-setg
		if thg:GetCount()>0 then
			-- 将未选择盖放的卡片（thg）按效果加入持有者手卡
			Duel.SendtoHand(thg,nil,REASON_EFFECT)
			-- 向对方展示加入手卡的卡片组thg
			Duel.ConfirmCards(1-tp,thg)
		end
		local msg=setg:Filter(Card.IsType,nil,TYPE_MONSTER)
		if msg:GetCount()>0 then
			-- 将选定盖放的怪兽以里侧守备表示特殊召唤到自己场上
			Duel.SpecialSummon(msg,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
			if msg:GetCount()==1 then
				-- 若里侧守备特殊召唤的怪兽恰好只有1只，则向对方确认该怪兽
				Duel.ConfirmCards(1-tp,msg)
			end
		end
		local ssg=setg:Filter(Card.IsType,nil,TYPE_TRAP)
		if ssg:GetCount()>0 then
			-- 将选定盖放的陷阱卡盖放到自己的魔法与陷阱区域
			Duel.SSet(tp,ssg)
		end
	end
	if e:GetLabel()==1 and sg:GetCount()>0 and c:IsRelateToChain() then
		-- 插入BreakEffect中断处理，使后续这张卡回到额外卡组与前面的回收·盖放视为不同时处理
		Duel.BreakEffect()
		-- 以效果将这张卡送回持有者的额外卡组
		Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
