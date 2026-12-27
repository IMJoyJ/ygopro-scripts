--トランスターン
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：把自己场上1只表侧表示怪兽送去墓地才能发动。和墓地的那只怪兽种族·属性相同而等级高1星的1只怪兽从卡组特殊召唤。
function c5288597.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：把自己场上1只表侧表示怪兽送去墓地才能发动。和墓地的那只怪兽种族·属性相同而等级高1星的1只怪兽从卡组特殊召唤。（【真实缺陷】e1:SetCountLimit缺少+EFFECT_COUNT_CODE_OATH，发动被无效时会错误计次）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetLabel(0)
	-- 【真实缺陷 / YGO263】卡文明文「这个卡名的卡在1回合只能发动1张」（卡片发动次数限制），但本行写成e1:SetCountLimit(1,5288597)，缺少+EFFECT_COUNT_CODE_OATH。实际影响：当《升级转变》的发动被《神之宣告》《魔宫的贿赂》等无效时，计数不会被回滚，导致本回合无法发动第2张《升级转变》。正确思路：应改为e1:SetCountLimit(1,5288597+EFFECT_COUNT_CODE_OATH)。
	e1:SetCountLimit(1,5288597)
	e1:SetCost(c5288597.cost)
	e1:SetTarget(c5288597.target)
	e1:SetOperation(c5288597.activate)
	c:RegisterEffect(e1)
end
-- 代价函数：将Label置为100作为来自cost调用的标记，用于与target协同完成选怪并送墓的校验
function c5288597.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	if chk==0 then return true end
end
-- 送墓代价过滤条件：原本是怪兽且原本等级大于0、场上表侧表示、可作为代价送墓，且卡组存在与其送墓后种族·属性相同而等级高1星的可特殊召唤怪兽
function c5288597.cfilter(c,e,tp)
	local lv=c:GetOriginalLevel()
	local rc=c:GetRaceInGrave()
	local att=c:GetAttributeInGrave()
	return bit.band(c:GetOriginalType(),TYPE_MONSTER)~=0 and lv>0 and c:IsFaceup() and c:IsAbleToGraveAsCost()
		-- 检查己方卡组中是否存在等级为lv+1、种族为rc、属性为att且可被此效果特殊召唤的怪兽
		and Duel.IsExistingMatchingCard(c5288597.spfilter,tp,LOCATION_DECK,0,1,nil,lv+1,rc,att,e,tp)
end
-- 特殊召唤过滤条件：符合指定等级、种族、属性且可被此效果特殊召唤的怪兽
function c5288597.spfilter(c,lv,rc,att,e,tp)
	return c:IsLevel(lv) and c:IsRace(rc) and c:IsAttribute(att) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 目标函数：校验发动条件与怪兽区空位，让玩家将己方场上1只满足cfilter的怪兽作为代价送去墓地，并用SetTargetCard建立关联后登记卡组特召信息
function c5288597.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if e:GetLabel()~=100 then return false end
		e:SetLabel(0)
		-- 检查己方怪兽区空位数是否大于-1（即至多满场时也能靠腾出1格来特殊召唤）
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
			-- 检查己方场上是否存在至少1只满足cfilter条件的表侧表示怪兽
			and Duel.IsExistingMatchingCard(c5288597.cfilter,tp,LOCATION_MZONE,0,1,nil,e,tp)
	end
	e:SetLabel(0)
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从己方怪兽区选择1只满足cfilter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c5288597.cfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 将选中的怪兽作为发动代价送去墓地
	Duel.SendtoGrave(tc,REASON_COST)
	-- 将送去墓地的那只怪兽设为当前连锁的关联对象，便于处理时读取其在墓地的种族·属性·等级
	Duel.SetTargetCard(tc)
	-- 登记本次连锁的操作信息：从己方卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果处理：确认怪兽区有空位且关联怪兽仍在墓地后，从卡组选择1只种族·属性相同而等级高1星的怪兽表侧表示特殊召唤
function c5288597.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方怪兽区已没有可用空位则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取在target中建立关联的墓地怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从己方卡组选择1只与墓地那只怪兽种族·属性相同、等级高1星且可特殊召唤的怪兽
	local g=Duel.SelectMatchingCard(tp,c5288597.spfilter,tp,LOCATION_DECK,0,1,1,nil,tc:GetLevel()+1,tc:GetRace(),tc:GetAttribute(),e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽表侧表示特殊召唤到己方场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
