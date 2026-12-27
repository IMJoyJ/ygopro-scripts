--クリクリンク＠イグニスター
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方回合，把自己场上1只「@火灵天星」怪兽解放才能发动。这张卡从手卡·墓地特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
-- ②：从额外卡组特殊召唤的电子界族怪兽在自己场上存在，自己场上的电子界族怪兽为对象的效果发动时，把这张卡解放才能发动。那个效果无效。
local s,id,o=GetID()
-- 初始化卡片效果：注册①（手卡·墓地二速解放特召并离场除外）与②（怪兽区二速解放自身无效效果）两个效果
function s.initial_effect(c)
	-- ①：自己·对方回合，把自己场上1只「@火灵天星」怪兽解放才能发动。这张卡从手卡·墓地特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：从额外卡组特殊召唤的电子界族怪兽在自己场上存在，自己场上的电子界族怪兽为对象的效果发动时，把这张卡解放才能发动。那个效果无效。【另注：真实缺陷】卡文要求“这个卡名的①②的效果1回合各能使用1次”，但脚本e2漏写e2:SetCountLimit(1,id+o)，导致同名卡同一回合内可多次发动②效果，需补加SetCountLimit(1,id+o)。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"效果无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.discon)
	e2:SetCost(s.discost)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
end
-- 定义①效果的解放素材过滤函数：筛选可解放的「@火灵天星」怪兽且解放后自己怪兽区仍有空位
function s.rfilter(c,tp)
	-- 检查怪兽是否为「@火灵天星」(0x135)字段、解放后自己怪兽区可用格数大于0，且为自己控制或表侧表示（兼容可解放对方怪兽的规则效果）
	return c:IsSetCard(0x135) and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 定义①效果的发动代价：检查并选择解放1只满足rfilter条件的怪兽
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查场上是否存在至少1只满足rfilter条件的可解放怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,s.rfilter,1,nil,tp) end
	-- 让玩家从可解放的怪兽中选择1只满足rfilter条件的怪兽
	local g=Duel.SelectReleaseGroup(tp,s.rfilter,1,1,nil,tp)
	-- 以代价原因解放所选怪兽
	Duel.Release(g,REASON_COST)
end
-- 定义①效果的发动目标：检查自身能否特殊召唤并登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁将特殊召唤自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的结算处理：若自身仍与效果相关且不受王家长眠之谷影响，则特殊召唤自身并赋予离场除外效果
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 校验自身仍与效果e关联、符合王家长眠之谷过滤，并以表侧表示特殊召唤自身且成功
	if c:IsRelateToEffect(e) and aux.NecroValleyFilter()(c) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
-- 定义②效果的站场条件过滤函数：筛选自己场上表侧表示、从额外卡组特殊召唤的电子界族怪兽
function s.cfilter(c,tp)
	return c:IsSummonLocation(LOCATION_EXTRA) and c:IsFaceup()
		and c:IsRace(RACE_CYBERSE) and c:IsControler(tp)
end
-- 定义②效果的对象过滤函数：筛选自己怪兽区表侧表示的电子界族怪兽
function s.tfilter(c,tp)
	return c:IsFaceup() and c:IsLocation(LOCATION_MZONE)
		and c:IsRace(RACE_CYBERSE) and c:IsControler(tp)
end
-- 定义②效果的发动条件：自身未处于战破状态、自己场上有从额外卡组特召的电子界族怪兽、连锁效果取对象且对象含自己场上的电子界族怪兽
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	-- 检查自己怪兽区是否存在从额外卡组特殊召唤的表侧表示电子界族怪兽
	if not Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil,tp) then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取触发连锁ev的所有对象卡组tg
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 【确认真实缺陷 / YGO347】校验对象卡组含自己场上电子界族怪兽，但使用了Duel.IsChainNegatable(ev)而非Duel.IsChainDisablable(ev)。原因：ocgcore中IsChainNegatable检查EFFECT_CANNOT_INACTIVATE（能否发动无效），而结算第81行Duel.NegateEffect(ev)内部检查is_chain_disablable/EFFECT_CANNOT_DISEFFECT（能否效果无效）；影响：遇到“发动不会被无效但效果可无效”的卡时会误禁发动，遇到“效果不会被无效但发动可无效”的卡时会误许发动却结算失败；修正思路：按卡文“那个效果无效”应改用Duel.IsChainDisablable(ev)。
	return tg and tg:IsExists(s.tfilter,1,nil,tp) and Duel.IsChainNegatable(ev)
end
-- 定义②效果的发动代价：检查自身可解放并作为代价解放自身
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	-- 以代价原因解放自身
	Duel.Release(c,REASON_COST)
end
-- 定义②效果的发动目标：登记将连锁效果eg无效的操作信息
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记当前连锁将使eg效果无效的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- 定义②效果的结算处理：使连锁ev的效果无效
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行使连锁ev的效果无效（内部调用is_chain_disablable判定EFFECT_CANNOT_DISEFFECT，与第69行误用的IsChainNegatable不一致）
	Duel.NegateEffect(ev)
end
