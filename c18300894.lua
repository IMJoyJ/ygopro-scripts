--シルクボムモース
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡存在，自己墓地有风属性怪兽2只以上存在的场合才能发动。这张卡特殊召唤，从自己墓地让1只风属性怪兽回到卡组。
-- ②：这张卡召唤·特殊召唤的场合才能发动。对方卡组最上面的卡给双方确认，那个种类的以下效果适用。
-- ●怪兽：确认的卡当作永续魔法卡使用在对方的魔法与陷阱区域表侧表示放置。
-- ●魔法·陷阱：确认的卡除外。
local s,id,o=GetID()
-- 注册卡片的初始效果：e1为手卡特召自身并回卡组的起动效果，e2/e3为召唤·特殊召唤成功时确认对方卡组顶并放置或除外的诱发选发效果
function s.initial_effect(c)
	-- ①：这张卡在手卡存在，自己墓地有风属性怪兽2只以上存在的场合才能发动。这张卡特殊召唤，从自己墓地让1只风属性怪兽回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤的场合才能发动。对方卡组最上面的卡给双方确认，那个种类的以下效果适用。●怪兽：确认的卡当作永续魔法卡使用在对方的魔法与陷阱区域表侧表示放置。●魔法·陷阱：确认的卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"确认卡组"
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.dktg)
	e2:SetOperation(s.dkop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- ①效果发动条件：自己墓地存在2只以上的风属性怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地中是否至少有2只风属性怪兽
	return Duel.IsExistingMatchingCard(Card.IsAttribute,tp,LOCATION_GRAVE,0,2,nil,ATTRIBUTE_WIND)
end
-- 过滤函数：筛选可以返回卡组的风属性怪兽
function s.tdfilter(c)
	return c:IsAttribute(ATTRIBUTE_WIND) and c:IsAbleToDeck()
end
-- ①效果目标检查：确认自己怪兽区有空位、自身可特殊召唤且墓地存在可返回卡组的风属性怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取自己墓地中所有满足 tdfilter 条件的可回卡组风属性怪兽
	local dg=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_GRAVE,0,nil)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and #dg>0 end
	-- 登记特殊召唤自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	-- 登记将自己墓地1只风属性怪兽返回卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,dg,1,tp,LOCATION_GRAVE)
end
-- ①效果处理：若自身仍与当前连锁相关联且特殊召唤成功，则受王家长眠之谷限制从自己墓地选1只风属性怪兽返回卡组并洗切
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否与当前连锁相关联并尝试表侧表示特殊召唤，若成功则继续处理
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 向自己玩家发送提示：请选择要返回卡组的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 从自己墓地选择1只满足 tdfilter 且受 NecroValleyFilter 校验的风属性怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE,0,1,1,nil)
		if g:GetCount()>0 then
			-- 为选中的怪兽显示被选择动画
			Duel.HintSelection(g)
			-- 将选中的风属性怪兽因效果返回持有者卡组并洗切
			Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end
-- ②效果目标检查：确认对方卡组有卡，且对方魔陷区有空位或自己可以执行除外操作
function s.dktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方卡组是否至少有1张卡
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>0
		-- 检查对方魔法与陷阱区域是否有空位，或自己玩家可以除外卡片（注：此处未初始化局部变量 r，实际为 nil 而非 LOCATION_REASON_TOFIELD）
		and (Duel.GetLocationCount(tp,LOCATION_SZONE,1-tp,r)>0 or Duel.IsPlayerCanRemove(tp))
	end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
end
-- 过滤函数：检查怪兽是否未被禁止、满足对方场上唯一性，且对方魔陷区有可用空位
function s.filter(c,p)
	local r=LOCATION_REASON_TOFIELD
	return not c:IsForbidden() and c:CheckUniqueOnField(c:GetOwner())
		-- 检查玩家 p 的魔法与陷阱区域是否有可用空位
		and Duel.GetLocationCount(p,LOCATION_SZONE,1-p,r)>0
end
-- ②效果处理：确认对方卡组最上面1张卡，若是怪兽则尝试当作永续魔法表侧放置到对方魔陷区（否则送墓），若是魔陷则除外（真实脚本缺陷 YGO375：Duel.MoveToField 移离卡组顶前未调用 Duel.DisableShuffleCheck()，会导致结算后 ocgcore 强制洗切对方卡组）
function s.dkop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息获取对象玩家 p（即自己）
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 让双方确认对方卡组最上面的1张卡
	Duel.ConfirmDecktop(1-p,1)
	-- 获取对方卡组最上面1张卡组成的卡片组 g
	local g=Duel.GetDecktopGroup(1-p,1)
	if g:IsExists(Card.IsType,1,nil,TYPE_MONSTER) then
		if g:IsExists(s.filter,1,nil,1-p,p) then
			local tc=g:GetFirst()
			-- 将卡组顶的怪兽移动到对方魔法与陷阱区域表侧表示放置（真实脚本缺陷 YGO375：从 Duel.GetDecktopGroup 获取卡组顶卡后直接 Duel.MoveToField 移离卡组，未调用 Duel.DisableShuffleCheck()，ocgcore field::remove_card 会置位 shuffle_deck_check 并在结算后强制洗切对方卡组）
			Duel.MoveToField(tc,p,1-p,LOCATION_SZONE,POS_FACEUP,true)
			-- 当作永续魔法卡使用
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetCode(EFFECT_CHANGE_TYPE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
			tc:RegisterEffect(e1)
		else
			-- 若无法放置到对方魔法与陷阱区域，则以规则送去墓地
			Duel.SendtoGrave(g,REASON_RULE,p)
		end
	elseif g:IsExists(Card.IsType,1,nil,TYPE_SPELL+TYPE_TRAP) and g:IsExists(Card.IsAbleToRemove,1,nil,p) then
		-- 若确认的卡是魔法·陷阱且可被玩家 p 除外，则将其表侧表示除外
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT,p)
	end
end
