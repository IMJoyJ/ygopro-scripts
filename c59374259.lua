--空牙団の奥義
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：以最多有自己场上的「空牙团」怪兽种类数量的场上的表侧表示卡为对象才能发动。那些卡破坏。自己场上有8星以上以及连接3以上的「空牙团」怪兽各存在的场合，也能作为代替把作为对象的卡全部除外。
-- ②：这张卡在墓地存在的状态，自己场上有8星以上或连接3以上的「空牙团」怪兽特殊召唤的场合才能发动。这张卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：注册①卡的发动（取对象破坏场上表侧卡，满足条件可代替全部除外）和②墓地回收效果，二者通过 CountLimit(1,id) 共享同名卡1回合1次的使用限制。
function s.initial_effect(c)
	-- ①：以最多有自己场上的「空牙团」怪兽种类数量的场上的表侧表示卡为对象才能发动。那些卡破坏。自己场上有8星以上以及连接3以上的「空牙团」怪兽各存在的场合，也能作为代替把作为对象的卡全部除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的状态，自己场上有8星以上或连接3以上的「空牙团」怪兽特殊召唤的场合才能发动。这张卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- 「空牙团」怪兽过滤函数：检查是否是表侧表示的「空牙团」(0x114)怪兽。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x114)
end
-- ①效果的 target 函数：校验转移对象、检查自己场上存在「空牙团」怪兽及场上存在可取对象的表侧卡，选择最多等于「空牙团」种类数量的卡并设置操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 YGO304】对象转移校验 if chkc then 缺少 chkc~=e:GetHandler() and 排除自身，与同函数下方 Duel.IsExistingTarget / Duel.SelectTarget 排除 e:GetHandler() 不一致；因本卡是速攻魔法，发动结算期间正处于场上表侧表示，暗迁士等转对象效果可将破坏/除外对象非法转移到本卡自身。应改为 if chkc then return chkc~=e:GetHandler() and chkc:IsOnField() and chkc:IsFaceup() end。
	if chkc then return chkc:IsOnField() and chkc:IsFaceup() end
	-- 发动前提检查：自己怪兽区至少存在1只表侧表示的「空牙团」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 确认双方场上至少存在1张本卡以外的表侧表示卡可作为效果对象。
		and Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 获取自己怪兽区全部表侧表示的「空牙团」怪兽组成卡片组 g。
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil)
	local ct=g:GetClassCount(Card.GetCode)
	-- 向玩家发送'请选择要破坏的卡'提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从双方场上选择1至 ct（自己场上「空牙团」怪兽种类数）张本卡以外的表侧表示卡作为对象。
	local sg=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,e:GetHandler())
	-- 检查自己场上是否同时存在8星以上的「空牙团」怪兽。
	if not (Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_MZONE,0,1,nil)
			-- 检查自己场上是否同时存在连接3以上的「空牙团」怪兽。
			and Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_MZONE,0,1,nil)
			and sg:IsExists(Card.IsAbleToRemove,1,nil)) then
		-- 在不满足代替除外条件（无法确定能否除外）时，设置操作信息为破坏选中的对象卡。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
	end
end
-- 代替除外条件过滤函数1：检查是否是表侧表示、8星以上的「空牙团」怪兽。
function s.cfilter1(c)
	return c:IsFaceup() and c:IsSetCard(0x114) and c:IsLevelAbove(8)
end
-- 代替除外条件过滤函数2：检查是否是表侧表示、连接3以上的「空牙团」怪兽。
function s.cfilter2(c)
	return c:IsFaceup() and c:IsSetCard(0x114) and c:IsLinkAbove(3)
end
-- ①效果的 operation 函数：筛选仍与本连锁有关联的对象卡，若全部可除外且自己场上同时存在8星以上和连接3以上「空牙团」怪兽，则可选择全部表侧除外代替破坏。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁全部对象卡并过滤出仍与当前连锁有关联（IsRelateToChain）的卡片组 g。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToChain,nil)
	-- 检查对象卡组 g 中是否全部卡片都可以被除外（不存在不可除外的卡）。
	if not g:IsExists(aux.NOT(Card.IsAbleToRemove),1,nil)
		-- 再次确认自己怪兽区存在8星以上的表侧表示「空牙团」怪兽。
		and Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_MZONE,0,1,nil)
		-- 再次确认自己怪兽区存在连接3以上的表侧表示「空牙团」怪兽。
		and Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_MZONE,0,1,nil)
		-- 询问发动玩家是否选择'作为代替除外'。
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否作为代替除外？"
		-- 将作为对象的卡片组 g 全部以表侧表示效果除外。
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	else
		-- 将作为对象的卡片组 g 全部用效果破坏。
		Duel.Destroy(g,REASON_EFFECT)
	end
end
-- ②效果的触发过滤函数：检查特殊召唤的怪兽是否为自己控制、表侧表示、8星以上或连接3以上的「空牙团」怪兽。
function s.cthfilter(c,tp)
	return c:IsSetCard(0x114) and c:IsFaceup() and c:IsControler(tp)
		and (c:IsLevelAbove(8) or c:IsLinkAbove(3))
end
-- ②效果的发动条件函数：判断刚特殊召唤成功的怪兽组 eg 中是否存在满足 s.cthfilter 的怪兽。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cthfilter,1,nil,tp)
end
-- ②效果的 target 函数：确认墓地中的这张卡可以加入手卡，并设置回手操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置当前连锁的操作信息：预计将这张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ②效果的 operation 函数：确认这张卡仍与连锁有关联且不受王家长眠之谷影响后将其加入手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查本卡是否仍与当前连锁有关联，且通过王家长眠之谷效果校验（aux.NecroValleyFilter）。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将这张卡从墓地加入持有者手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
