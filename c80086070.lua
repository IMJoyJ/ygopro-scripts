--ベアルクティ－グラン＝シャリオ
-- 效果：
-- 这张卡不能同调召唤，等级差直到7为止从自己场上把8星以上的调整1只和调整以外的同调怪兽1只送去墓地的场合才能特殊召唤。
-- ①：这张卡特殊召唤成功的场合，以这张卡以外的场上最多2张卡为对象才能发动。那些卡破坏。
-- ②：1回合1次，自己场上的「北极天熊」卡为对象的卡的效果发动时，把自己的手卡·场上1只怪兽解放才能发动。那个发动无效。
function c80086070.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能同调召唤
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 等级差直到7为止从自己场上把8星以上的调整1只和调整以外的同调怪兽1只送去墓地的场合才能特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_EXTRA)
	e2:SetCondition(c80086070.sprcon)
	e2:SetTarget(c80086070.sprtg)
	e2:SetOperation(c80086070.sprop)
	c:RegisterEffect(e2)
	-- ①：这张卡特殊召唤成功的场合，以这张卡以外的场上最多2张卡为对象才能发动。那些卡破坏。（【缺陷】destg的chkc分支误写为chkc:IsControler(tp) and chkc:IsOnField()，既漏掉了排除自身chkc~=e:GetHandler()又错误限制了控制者为tp）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(80086070,0))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetTarget(c80086070.destg)
	e3:SetOperation(c80086070.desop)
	c:RegisterEffect(e3)
	-- ②：1回合1次，自己场上的「北极天熊」卡为对象的卡的效果发动时，把自己的手卡·场上1只怪兽解放才能发动。那个发动无效。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(80086070,1))
	e4:SetCategory(CATEGORY_NEGATE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(c80086070.negcon)
	e4:SetCost(c80086070.negcost)
	e4:SetTarget(c80086070.negtg)
	e4:SetOperation(c80086070.negop)
	c:RegisterEffect(e4)
end
-- 定义过滤函数tgrfilter：筛选表侧表示、等级1以上且能作为代价送去墓地的怪兽
function c80086070.tgrfilter(c)
	return c:IsFaceup() and c:IsLevelAbove(1) and c:IsAbleToGraveAsCost()
end
-- 定义过滤函数tgrfilter1：筛选等级8以上的调整怪兽
function c80086070.tgrfilter1(c)
	return c:IsType(TYPE_TUNER) and c:IsLevelAbove(8)
end
-- 定义过滤函数tgrfilter2：筛选非调整的同调怪兽
function c80086070.tgrfilter2(c)
	return not c:IsType(TYPE_TUNER) and c:IsType(TYPE_SYNCHRO)
end
-- 定义过滤函数mnfilter：检查卡片组g中是否存在与当前卡c满足等级差为7关系的另一张卡
function c80086070.mnfilter(c,g)
	return g:IsExists(c80086070.mnfilter2,1,c,c)
end
-- 定义过滤函数mnfilter2：检查两张怪兽的等级差是否恰好为7
function c80086070.mnfilter2(c,mc)
	return c:GetLevel()-mc:GetLevel()==7
end
-- 定义组合校验函数fselect：检查选出的2张卡包含1只8星以上调整、1只非调整同调怪兽、两者等级差为7，且离场后额外怪兽区仍有空位
function c80086070.fselect(g,tp,sc)
	return g:GetCount()==2
		and g:IsExists(c80086070.tgrfilter1,1,nil) and g:IsExists(c80086070.tgrfilter2,1,nil)
		and g:IsExists(c80086070.mnfilter,1,nil,g)
		-- 检查将所选怪兽组g送去墓地后，自己场上是否有可供这张卡从额外卡组特殊召唤的空位
		and Duel.GetLocationCountFromEx(tp,tp,g,sc)>0
end
-- 特殊召唤手续的条件函数sprcon：检查自己怪兽区是否存在满足fselect条件的2只怪兽组合
function c80086070.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己怪兽区满足tgrfilter条件的全部表侧表示怪兽作为候选组g
	local g=Duel.GetMatchingGroup(c80086070.tgrfilter,tp,LOCATION_MZONE,0,nil)
	return g:CheckSubGroup(c80086070.fselect,2,2,tp,c)
end
-- 特殊召唤手续的选择函数sprtg：提示玩家选择满足fselect条件的2只怪兽并保存到LabelObject供后续送墓
function c80086070.sprtg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己怪兽区满足tgrfilter条件的全部表侧表示怪兽作为候选组g
	local g=Duel.GetMatchingGroup(c80086070.tgrfilter,tp,LOCATION_MZONE,0,nil)
	-- 向玩家tp发送提示消息，要求选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=g:SelectSubGroup(tp,c80086070.fselect,true,2,2,tp,c)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 特殊召唤手续的执行函数sprop：将LabelObject中保存的2只怪兽送去墓地并释放卡片组
function c80086070.sprop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将选定的怪兽组g以REASON_SPSUMMON原因送去墓地
	Duel.SendtoGrave(g,REASON_SPSUMMON)
	g:DeleteGroup()
end
-- ①效果的target函数destg：检查并选择这张卡以外的场上1～2张卡作为破坏对象并登记操作信息（【缺陷】第88行chkc校验漏写自身排除且误限控制者为tp）
function c80086070.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】真实脚本缺陷：对象转移校验if chkc branch误写为chkc:IsControler(tp) and chkc:IsOnField()，一方面缺少自身排除(chkc~=e:GetHandler())，暗迁士等转对象效果可能将对象转移至本卡自身，违反卡文「以这张卡以外的」；另一方面误加了chkc:IsControler(tp)，错误排除了对方场上的卡，与IsExistingTarget/SelectTarget的双方场上范围不一致。正确写法应为：if chkc then return chkc:IsOnField() and chkc~=e:GetHandler() end
	if chkc then return chkc:IsControler(tp) and chkc:IsOnField() end
	-- 检查发动条件：场上是否存在至少1张这张卡以外且能成为效果对象的卡
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向玩家tp发送提示消息，要求选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp选择这张卡以外的双方场上1～2张卡作为效果对象
	local dg=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,2,e:GetHandler())
	-- 登记破坏操作信息，目标为所选对象卡片组dg及其数量
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,dg:GetCount(),0,0)
end
-- ①效果的operation函数desop：筛选仍与效果保持联系的对象卡并将其破坏
function c80086070.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁对象卡片组并过滤出仍与效果e保持联系的卡
	local dg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if #dg>0 then
		-- 将仍保持联系的对象卡片组dg以效果破坏
		Duel.Destroy(dg,REASON_EFFECT)
	end
end
-- 定义过滤函数negfilter：筛选自己场上表侧表示的「北极天熊」卡
function c80086070.negfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0x163) and c:IsOnField() and c:IsControler(tp)
end
-- ②效果的condition函数negcon：检查自身未被战破、对方/双方发动了取对象效果、对象中包含自己场上的「北极天熊」卡且该连锁发动可被无效
function c80086070.negcon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取正在连锁的效果ev所取的对象卡片组
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 判断对象中是否存在满足negfilter的卡且该连锁发动可以被无效
	return tg and tg:IsExists(c80086070.negfilter,1,nil,tp) and Duel.IsChainNegatable(ev)
end
-- 定义过滤函数costfilter：筛选己方或对方表侧表示的怪兽作为可解放候选
function c80086070.costfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and (c:IsControler(tp) or c:IsFaceup())
end
-- 定义过滤函数excostfilter：筛选墓地中带北极天熊代替解放效果(16471775/89264428)且可除外的卡
function c80086070.excostfilter(c,tp)
	return c:IsAbleToRemove() and (c:IsHasEffect(16471775,tp) or c:IsHasEffect(89264428,tp))
end
-- ②效果的cost函数negcost：汇总手卡·场上可解放怪兽及墓地可代替解放除外的卡，选择1张支付代价
function c80086070.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取玩家tp可解放的怪兽组（包含手卡），再用costfilter筛选
	local g1=Duel.GetReleaseGroup(tp,true):Filter(c80086070.costfilter,nil,tp)
	-- 获取玩家tp墓地中可作为代替解放除外的卡组
	local g2=Duel.GetMatchingGroup(c80086070.excostfilter,tp,LOCATION_GRAVE,0,nil,tp)
	g1:Merge(g2)
	if chk==0 then return #g1>0 end
	-- 向玩家tp发送提示消息，要求选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local rg=g1:Select(tp,1,1,nil)
	local tc=rg:GetFirst()
	local te=tc:IsHasEffect(16471775,tp) or tc:IsHasEffect(89264428,tp)
	if te then
		te:UseCountLimit(tp)
		-- 若选中的卡带有墓地代替解放效果，则将其表侧表示除外以代替解放
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT+REASON_REPLACE)
	else
		-- 消耗所选怪兽可能使用的额外解放效果（如暗影敌托邦）的使用次数
		aux.UseExtraReleaseCount(rg,tp)
		-- 将选中的怪兽tc作为代价(REASON_COST)解放
		Duel.Release(tc,REASON_COST)
	end
end
-- ②效果的target函数negtg：发动阶段恒成立并登记无效发动的操作信息
function c80086070.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记CATEGORY_NEGATE操作信息，目标为触发本效果的连锁卡组eg
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- ②效果的operation函数negop：使触发连锁的发动无效
function c80086070.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁ev的发动无效
	Duel.NegateActivation(ev)
end
