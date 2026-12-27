--真超量機神王ブラスター・マグナ
-- 效果：
-- 包含「超级量子」怪兽的效果怪兽2只以上
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：连接召唤的这张卡不会被对方的效果破坏。
-- ②：每次有同名卡不在自己场上存在的「超级量子」超量怪兽从额外卡组往这张卡所连接区特殊召唤发动。自己从卡组抽1张。
-- ③：这张卡所连接区的超量怪兽被战斗或者对方的效果破坏的场合才能发动。原本属性和那只超量怪兽相同的1只「超级量子」怪兽从卡组特殊召唤。
function c95493471.initial_effect(c)
	-- 设定连接召唤手续：使用至少2只效果怪兽作为连接素材，并由lcheck检查素材组中至少包含1只「超级量子」怪兽
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2,99,c95493471.lcheck)
	c:EnableReviveLimit()
	-- 对应效果原文：「①：连接召唤的这张卡不会被对方的效果破坏。」注册自身永续效果e1（仅在连接召唤出场的场合生效）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetCondition(c95493471.indcon)
	-- 设置不会被效果破坏的判定函数aux.indoval，仅在效果发动方为对方（1-tp）时防止破坏
	e1:SetValue(aux.indoval)
	c:RegisterEffect(e1)
	-- 对应效果原文：「②：每次有同名卡不在自己场上存在的「超级量子」超量怪兽从额外卡组往这张卡所连接区特殊召唤发动。自己从卡组抽1张。」注册诱发必发效果e2（响应特殊召唤成功事件）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95493471,0))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c95493471.drcon)
	e2:SetTarget(c95493471.drtg)
	e2:SetOperation(c95493471.drop)
	c:RegisterEffect(e2)
	-- 对应效果原文：「③：这张卡所连接区的超量怪兽被战斗或者对方的效果破坏的场合才能发动。原本属性和那只超量怪兽相同的1只「超级量子」怪兽从卡组特殊召唤。」注册诱发选发效果e3（卡名一回合一次，可在伤害步骤发动）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(95493471,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,95493471)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c95493471.spcon)
	e3:SetTarget(c95493471.sptg)
	e3:SetOperation(c95493471.spop)
	c:RegisterEffect(e3)
end
-- 连接素材检查函数：要求素材卡片组g中至少包含1只卡名含有「超级量子」（0xdc）的怪兽
function c95493471.lcheck(g)
	return g:IsExists(Card.IsLinkSetCard,1,nil,0xdc)
end
-- 效果①的适用条件：确认这张卡是通过连接召唤（SUMMON_TYPE_LINK）登场的
function c95493471.indcon(e)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- 效果②的事件卡过滤函数：检查特殊召唤的卡是否为从额外卡组特召到这张卡所连接区的「超级量子」超量怪兽，且自己场上不存在其他同名表侧表示怪兽
function c95493471.cfilter(c,lg,tp)
	return c:IsSetCard(0xdc) and c:IsType(TYPE_XYZ) and c:IsSummonLocation(LOCATION_EXTRA) and lg:IsContains(c)
		-- 检查自己场上除这只怪兽c本身外是否不存在与c同名的表侧表示怪兽
		and not Duel.IsExistingMatchingCard(c95493471.drfilter,tp,LOCATION_MZONE,0,1,c,c:GetCode())
end
-- 同名卡过滤函数：判定卡片c是否为表侧表示且卡名等于code
function c95493471.drfilter(c,code)
	return c:IsFaceup() and c:IsCode(code)
end
-- 效果②的发动条件：获取这张卡当前的连接组lg，检查事件组eg中是否存在满足cfilter的怪兽。【脚本缺陷】：此处仅用GetLinkedGroup()检查仍在场上的怪兽，未配合GetLinkedZone()与GetPreviousSequence()/GetPreviousControler()处理召唤后立刻离场的怪兽，可能导致必发抽卡效果漏触发
function c95493471.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取这张卡当前所连接区的怪兽组lg。【脚本缺陷】：仅依赖GetLinkedGroup()无法识别在时点处理前已经离场（如被破坏/送墓/除外）的原连接区特召怪兽，导致本应必发的②效果在彼岸式自爆或连锁离场等场景下漏触发；应参照本卡spcon的做法，改用GetLinkedZone()结合c:IsLocation(LOCATION_MZONE)与c:GetPreviousControler()/c:GetPreviousSequence()进行判断
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(c95493471.cfilter,1,nil,lg,tp)
end
-- 效果②的目标函数：必发效果无需发动前条件校验，设置目标玩家tp、抽卡参数1并登记抽卡操作信息
function c95493471.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为发动玩家tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为1（抽1张卡）
	Duel.SetTargetParam(1)
	-- 登记当前连锁的操作信息：预计由tp抽1张卡（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果②的效果处理：读取目标玩家和抽卡数量参数并执行抽卡
function c95493471.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中读取目标玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽取d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 效果③的事件卡过滤函数：使用离场前位置和序号配合连接区掩码判断被破坏的卡是否曾位于连接区，且为因战斗或对方效果破坏的超量怪兽
function c95493471.cfilter2(c,tp,zone)
	local seq=c:GetPreviousSequence()
	if c:IsPreviousControler(1-tp) then seq=seq+16 end
	return c:IsPreviousLocation(LOCATION_MZONE) and bit.extract(zone,seq)~=0 and c:IsType(TYPE_XYZ)
		and (c:IsReason(REASON_BATTLE) or c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)
end
-- 效果③的发动条件：获取连接区掩码并筛选满足cfilter2的破坏怪兽组g，合并它们的原本属性存入Label，至少存在1只时可发动
function c95493471.spcon(e,tp,eg,ep,ev,re,r,rp)
	local zone=e:GetHandler():GetLinkedZone()
	local g=eg:Filter(c95493471.cfilter2,nil,tp,zone)
	local attr=0
	-- 遍历卡片组g中的每一只满足条件的被破坏超量怪兽tc
	for tc in aux.Next(g) do
		attr=attr|tc:GetOriginalAttribute()
	end
	e:SetLabel(attr)
	return #g>0
end
-- 效果③的特召过滤函数：判定卡组中的怪兽c是否为「超级量子」、可被特殊召唤且原本属性包含在Label记录的属性位掩码attr内
function c95493471.spfilter(c,e,tp,attr)
	return c:IsSetCard(0xdc) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:GetOriginalAttribute()&attr>0
end
-- 效果③的目标函数：检查己方怪兽区有空位且卡组存在满足spfilter的怪兽，并登记从卡组特殊召唤的操作信息
function c95493471.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查阶段（chk==0）判定己方怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方卡组是否存在至少1只满足spfilter的可特殊召唤「超级量子」怪兽
		and Duel.IsExistingMatchingCard(c95493471.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp,e:GetLabel()) end
	-- 登记当前连锁的操作信息：预计从己方卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果③的效果处理：确认怪兽区仍有空位后，从卡组选择1只满足spfilter的「超级量子」怪兽表侧表示特殊召唤
function c95493471.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方怪兽区已无空位则中止特殊召唤处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动玩家tp发送选择提示消息（HINTMSG_SPSUMMON），提示其选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家tp从己方卡组选择1只满足spfilter的怪兽
	local g=Duel.SelectMatchingCard(tp,c95493471.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,e:GetLabel())
	if g:GetCount()>0 then
		-- 将选中的怪兽g以表侧表示特殊召唤到己方场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
