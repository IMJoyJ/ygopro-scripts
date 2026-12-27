--超天新龍オッドアイズ・レボリューション・ドラゴン
-- 效果：
-- ←12 【灵摆】 12→
-- ①：自己不是龙族怪兽不能灵摆召唤。这个效果不会被无效化。
-- ②：以自己墓地1只龙族的融合·同调·超量怪兽为对象才能发动。这张卡破坏，那只怪兽特殊召唤。
-- 【怪兽效果】
-- 这张卡不能通常召唤。用从手卡的灵摆召唤或者把自己场上的龙族的融合·同调·超量怪兽各1只解放的场合才能特殊召唤。
-- ①：把这张卡从手卡丢弃，支付500基本分才能发动。从卡组把1只8星以下的龙族灵摆怪兽加入手卡。
-- ②：这张卡的攻击力·守备力上升对方基本分一半的数值。
-- ③：1回合1次，把基本分支付一半才能发动。这张卡以外的双方的场上·墓地的卡全部回到持有者卡组。
function c16306932.initial_effect(c)
	-- 为灵摆怪兽注册灵摆属性（包括灵摆召唤以及作为灵摆卡发动的默认效果）
	aux.EnablePendulumAttribute(c)
	-- 允许这张特殊召唤怪兽从手卡进行灵摆召唤并在成功时解除苏生限制
	aux.EnableReviveLimitPendulumSummonable(c,LOCATION_HAND)
	-- 灵摆效果①：自己不是龙族怪兽不能灵摆召唤。这个效果不会被无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CAN_FORBIDDEN)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c16306932.psplimit)
	c:RegisterEffect(e1)
	-- 灵摆效果②：以自己墓地1只龙族的融合·同调·超量怪兽为对象才能发动。这张卡破坏，那只怪兽特殊召唤。【缺陷】e2:SetCategory仅设了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_DESTROY，与第88行SetOperationInfo及第94行Duel.Destroy不一致，会影响按分类检测破坏效果的判定
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(16306932,0))  --"特殊召唤墓地怪兽"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_PZONE)
	e2:SetTarget(c16306932.sptg)
	e2:SetOperation(c16306932.spop)
	c:RegisterEffect(e2)
	-- 怪兽效果：这张卡不能通常召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 将特殊召唤条件返回值固定为false，禁止通过通常方式或常规苏生特殊召唤（仅限自身手续或从手卡灵摆召唤）
	e3:SetValue(aux.FALSE)
	c:RegisterEffect(e3)
	-- 怪兽效果：用从手卡的灵摆召唤或者把自己场上的龙族的融合·同调·超量怪兽各1只解放的场合才能特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_SPSUMMON_PROC)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e4:SetRange(LOCATION_HAND)
	e4:SetCondition(c16306932.hspcon)
	e4:SetTarget(c16306932.hsptg)
	e4:SetOperation(c16306932.hspop)
	c:RegisterEffect(e4)
	-- 怪兽效果①：把这张卡从手卡丢弃，支付500基本分才能发动。从卡组把1只8星以下的龙族灵摆怪兽加入手卡。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(16306932,1))  --"卡组检索"
	e5:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_HAND)
	e5:SetCost(c16306932.thcost)
	e5:SetTarget(c16306932.thtg)
	e5:SetOperation(c16306932.thop)
	c:RegisterEffect(e5)
	-- 怪兽效果②：这张卡的攻击力·守备力上升对方基本分一半的数值。
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetCode(EFFECT_UPDATE_ATTACK)
	e6:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e6:SetRange(LOCATION_MZONE)
	e6:SetValue(c16306932.atkval)
	c:RegisterEffect(e6)
	local e7=e6:Clone()
	e7:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e7)
	-- 怪兽效果③：1回合1次，把基本分支付一半才能发动。这张卡以外的双方的场上·墓地的卡全部回到持有者卡组。
	local e8=Effect.CreateEffect(c)
	e8:SetCategory(CATEGORY_TODECK)
	e8:SetType(EFFECT_TYPE_IGNITION)
	e8:SetRange(LOCATION_MZONE)
	e8:SetCountLimit(1)
	e8:SetCost(c16306932.tdcost)
	e8:SetTarget(c16306932.tdtg)
	e8:SetOperation(c16306932.tdop)
	c:RegisterEffect(e8)
end
-- 创建3个类型判定函数（融合、同调、超量），供后续分组挑选解放怪兽时检查是否各含1只
c16306932.spchecks=aux.CreateChecks(Card.IsType,{TYPE_FUSION,TYPE_SYNCHRO,TYPE_XYZ})
-- 灵摆召唤限制判定：禁止灵摆召唤种族不是龙族的怪兽
function c16306932.psplimit(e,c,tp,sumtp,sumpos)
	return not c:IsRace(RACE_DRAGON) and bit.band(sumtp,SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM
end
-- 筛查自己墓地中可作为灵摆效果②对象并能被正常特殊召唤的龙族融合·同调·超量怪兽
function c16306932.spfilter(c,e,tp)
	return c:IsRace(RACE_DRAGON) and c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 灵摆效果②的发动与对象校验：检查自己怪兽区有空位且墓地存在满足条件的龙族融合·同调·超量怪兽
function c16306932.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c16306932.spfilter(chkc,e,tp) end
	-- 检查自己主怪兽区是否至少有1个空位（用于后续特殊召唤）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只符合条件的龙族融合·同调·超量怪兽作为取对象候选
		and Duel.IsExistingTarget(c16306932.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向玩家发送提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只符合条件的龙族融合·同调·超量怪兽设为本连锁的对象
	local g=Duel.SelectTarget(tp,c16306932.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置本次连锁关于破坏自身（灵摆区本卡）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
	-- 设置本次连锁关于特殊召唤对象怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 灵摆效果②的处理：若自身仍在场则将其破坏，破坏成功且对象仍与效果有联系时将其表侧特殊召唤
function c16306932.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁设定的第一个对象卡（即墓地中的龙族融合·同调·超量怪兽）
	local tc=Duel.GetFirstTarget()
	-- 确认自身仍与效果有联系并执行效果破坏，成功后确认对象卡仍与效果有联系。【缺陷】e2:SetCategory未包含CATEGORY_DESTROY（仅写了CATEGORY_SPECIAL_SUMMON），此处实际调用Duel.Destroy(c,REASON_EFFECT)属于漏标分类
	if c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)~=0 and tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上（不无视召唤条件与苏生限制）
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 手卡特殊召唤手续的成立条件检查：确认自己场上存在可为特召解放的龙族融合·同调·超量怪兽各1只且解放后有足够空位
function c16306932.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己场上可用于特殊召唤解放的龙族怪兽组
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(Card.IsRace,nil,RACE_DRAGON)
	-- 检查上述龙族怪兽组能否挑出融合·同调·超量各1只的组合，并保证解放后主怪兽区有空位
	return g:CheckSubGroupEach(c16306932.spchecks,aux.mzctcheckrel,tp,REASON_SPSUMMON)
end
-- 手卡特殊召唤手续的选择过程：让玩家挑选要解放的龙族融合·同调·超量怪兽各1只并暂存至LabelObject
function c16306932.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己场上可用于特殊召唤解放的龙族怪兽组
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(Card.IsRace,nil,RACE_DRAGON)
	-- 向玩家发送提示消息：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家按融合·同调·超量各1只的规则从龙族怪兽组中挑选解放组合（可取消）
	local sg=g:SelectSubGroupEach(tp,c16306932.spchecks,true,aux.mzctcheckrel,tp,REASON_SPSUMMON)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 手卡特殊召唤手续的执行过程：将暂存的怪兽组以特殊召唤为原因解放并释放该Group内存
function c16306932.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将选中的怪兽组以REASON_SPSUMMON解放
	Duel.Release(g,REASON_SPSUMMON)
	g:DeleteGroup()
end
-- 怪兽效果①的发动代价：确认本卡在手卡可丢弃且能支付500基本分，然后丢弃本卡并支付500LP
function c16306932.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件：本卡可作为代价丢弃且控制者拥有至少500基本分可支付
	if chk==0 then return e:GetHandler():IsDiscardable() and Duel.CheckLPCost(tp,500) end
	-- 将手卡中的本卡作为代价丢弃送入墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
	-- 让控制者支付500点基本分
	Duel.PayLPCost(tp,500)
end
-- 检索筛选器：判定卡是否为可加入手卡的8星以下龙族灵摆怪兽
function c16306932.thfilter(c)
	return c:IsType(TYPE_PENDULUM) and c:IsRace(RACE_DRAGON) and c:IsLevelBelow(8) and c:IsAbleToHand()
end
-- 怪兽效果①的目标函数：检查卡组是否存在可检索怪兽并登记操作信息
function c16306932.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1只满足条件的8星以下龙族灵摆怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c16306932.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置本次连锁从卡组加入1张手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 怪兽效果①的处理：从卡组选1只8星以下龙族灵摆怪兽加入手卡并向对方展示确认
function c16306932.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只满足条件的8星以下龙族灵摆怪兽
	local g=Duel.SelectMatchingCard(tp,c16306932.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果原因加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认刚刚加入手卡的怪兽
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 怪兽效果②的数值计算：返回对方当前基本分一半（向下取整）的数值
function c16306932.atkval(e,c)
	-- 读取对方玩家当前基本分除以2并向下取整
	return math.floor(Duel.GetLP(1-e:GetHandlerPlayer())/2)
end
-- 怪兽效果③的发动代价：支付自己当前基本分一半（向下取整）
function c16306932.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 让控制者支付自身当前基本分一半（向下取整）作为代价
	Duel.PayLPCost(tp,math.floor(Duel.GetLP(tp)/2))
end
-- 怪兽效果③的目标函数：获取自身以外双方场上·墓地可回卡组的卡组并登记操作信息
function c16306932.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自身以外双方场上与墓地中所有可返回卡组的卡片组
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,e:GetHandler())
	if chk==0 then return g:GetCount()>0 end
	-- 设置本次连锁将上述卡组全部返回卡组的操作信息（注意：若发动时墓地有卡，王家长眠之谷disop会因tg含墓地卡而直接无效化本效果）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
end
-- 怪兽效果③的处理：获取自身以外双方场上·墓地可回卡组的卡并全部洗回持有者卡组
function c16306932.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自身以外双方场上·墓地中所有可返回卡组的卡片组。【缺陷/隐患】混合区域含LOCATION_GRAVE且未使用aux.NecroValleyFilter/NecroValleyNegateCheck；王谷disop仅在v严格等于LOCATION_GRAVE或发动时tg含墓地卡时自动拦截，若发动时墓地无卡而处理时新入卡且王谷在场，无过滤将错误地把墓地卡弹回卡组
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,aux.ExceptThisCard(e))
	if g:GetCount()>0 then
		-- 将卡片组全部以效果原因洗回各自持有者的卡组
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
