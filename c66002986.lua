--SR/CWW
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以最多有自己场上的风属性同调怪兽的种族种类数量的对方场上的卡为对象才能发动。那些卡破坏。
-- ②：对方把怪兽特殊召唤的场合，把墓地的这张卡除外，以自己场上1只风属性同调怪兽为对象才能发动。那只怪兽除外。那之后，这个效果除外的怪兽回到场上。
local s,id,o=GetID()
-- 初始化卡片效果：注册①（魔陷发动：按自己风属性同调怪兽种族种类数破坏对方卡）与②（墓地除外自身：对方特招时暂时除外并归还自己1只风属性同调怪兽）
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：以最多有自己场上的风属性同调怪兽的种族种类数量的对方场上的卡为对象才能发动。那些卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- ②：对方把怪兽特殊召唤的场合，把墓地的这张卡除外，以自己场上1只风属性同调怪兽为对象才能发动。那只怪兽除外。那之后，这个效果除外的怪兽回到场上。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"除外并回到场上"
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(s.rmcon)
	-- 设置②效果的发动代价为将墓地的这张卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
-- 定义①效果的计数过滤函数：表侧表示的风属性同调怪兽
function s.cfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WIND) and c:IsType(TYPE_SYNCHRO)
end
-- 定义①效果的发动检测与对象转移校验函数：确认对象属于对方场上，且自己场上有风属性同调怪兽、对方场上有可取对象的卡
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 检查自己怪兽区域是否存在至少1只表侧表示的风属性同调怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查对方场上是否存在至少1张可作为效果对象的卡
		and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取自己怪兽区域内所有表侧表示的风属性同调怪兽组
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil)
	local gc=g:GetClassCount(Card.GetRace)
	-- 提示玩家选择要破坏的对方场上的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从对方场上选择1至gc（种族种类数）张卡作为破坏对象
	local sg=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,gc,nil)
	-- 声明本次连锁将破坏所选对象卡sg的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- 定义①效果的处理函数：筛选仍与效果相关的对象卡并全部破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁对象卡片组并过滤出仍与当前效果相关的卡
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		-- 以效果原因破坏筛选出的对象卡
		Duel.Destroy(tg,REASON_EFFECT)
	end
end
-- 定义②效果的发动条件函数：特殊召唤成功的怪兽组eg中存在由对方玩家召唤的怪兽
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp)
end
-- 定义②效果的对象过滤函数：表侧表示、风属性、同调且可被除外的怪兽
function s.rmfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and c:IsAttribute(ATTRIBUTE_WIND)
		and c:IsAbleToRemove()
end
-- 定义②效果的发动检测与对象选择函数：从自己怪兽区选择1只风属性同调怪兽作为除外对象（注意第59行chkc校验遗漏控制者限定）
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验缺少chkc:IsControler(tp)限定，与同函数chk==0及SelectTarget仅限定自己场上（tp,LOCATION_MZONE,0）以及卡文「以自己场上1只风属性同调怪兽为对象」矛盾。若遭遇对象转移效果，可能非法将对象转移到对方场上的风属性同调怪兽上。应改为if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.rmfilter(chkc) end
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.rmfilter(chkc) end
	-- 检查自己怪兽区域是否存在至少1只可作为对象的风属性同调怪兽
	if chk==0 then return Duel.IsExistingTarget(s.rmfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示玩家选择要除外的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己怪兽区域选择1只风属性同调怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.rmfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 声明本次连锁将除外对象怪兽g的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 定义②效果的处理函数：将对象怪兽暂时除外，若成功进入除外区且未被替换为其他去向，则在中断后使其回到场上
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 检查tc仍与效果相关且为怪兽，并以暂时除外方式除外（REASON_TEMPORARY）判断是否成功
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) and Duel.Remove(tc,0,REASON_EFFECT+REASON_TEMPORARY)~=0
		and not tc:IsReason(REASON_REDIRECT) and tc:IsLocation(LOCATION_REMOVED) then
		-- 中断效果处理，使之后的回到场上操作与前面的除外处理视为不同时进行
		Duel.BreakEffect()
		-- 将暂时除外的怪兽tc返回到场上
		Duel.ReturnToField(tc)
	end
end
