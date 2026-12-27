--エルフェンノーツ～託選のアリスティア～
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次，①②的效果在同一连锁上不能发动。
-- ①：1回合1次，以自己场上1只表侧表示怪兽为对象才能发动。那只自己怪兽的位置向其他的自己的主要怪兽区域移动。
-- ②：自己场上有「耀圣」怪兽3只以上存在，对方把魔法·陷阱卡发动时才能发动。那个效果无效。自己场上有同调怪兽存在的场合，可以再把那张无效的卡破坏。
local s,id,o=GetID()
-- 注册卡片的三个效果：永续陷阱通用发动效果e1、①效果（移动自己场上表侧怪兽位置）e2及②效果（无效对方魔法·陷阱效果并可选破坏）e3。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，以自己场上1只表侧表示怪兽为对象才能发动。那只自己怪兽的位置向其他的自己的主要怪兽区域移动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"移动位置"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetHintTiming(TIMING_END_PHASE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.mvtg)
	e2:SetOperation(s.mvop)
	c:RegisterEffect(e2)
	-- ②：自己场上有「耀圣」怪兽3只以上存在，对方把魔法·陷阱卡发动时才能发动。那个效果无效。自己场上有同调怪兽存在的场合，可以再把那张无效的卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"效果无效"
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_CHAINING)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.discon)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
-- ①效果的取对象及发动校验函数：对象转移时确认对象为自己怪兽区表侧表示怪兽；发动时确认存在可选对象、主要怪兽区有空位，且同一连锁未发动过②效果。
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	-- 检查自己怪兽区域是否存在至少1只表侧表示怪兽作为可取对象。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
		-- 检查自己主要怪兽区域是否存在至少1个可用空格供怪兽移动。
		and Duel.GetLocationCount(tp,LOCATION_MZONE,PLAYER_NONE,0)>0
		-- 检查玩家是否未在同一连锁中注册过id+o标识，以确保①②效果不能在同一连锁上发动。
		and Duel.GetFlagEffect(tp,id+o)==0 end
	-- 为当前连锁注册标识id（连锁结束重置），用于阻止同一连锁上再发动②效果。
	Duel.RegisterFlagEffect(tp,id,RESET_CHAIN,0,1)
	-- 向自己玩家发送选择提示：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让自己从自己怪兽区域选择1只表侧表示怪兽作为效果对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ①效果结算函数：获取对象怪兽，若已不与当前连锁关联、不在自己怪兽区域或自己主要怪兽区域已无空格，则终止处理。
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToChain() or not tc:IsLocation(LOCATION_MZONE) or tc:IsControler(1-tp)
		-- 若自己主要怪兽区域已没有可供移动的空格，则直接结束结算。
		or Duel.GetLocationCount(tp,LOCATION_MZONE,PLAYER_NONE,0)<=0 then return end
	-- 向自己玩家发送选择提示：请选择要移动到的位置。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)  --"请选择要移动到的位置"
	-- 让自己从自己主要怪兽区域中选择1个可用空格并返回其位置位掩码。
	local seq=Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,0)
	local nseq=math.log(seq,2)
	-- 将对象怪兽移动到选定的主要怪兽区域序号位置。
	Duel.MoveSequence(tc,nseq)
end
-- 过滤函数：筛选表侧表示且卡名含有「耀圣」(0x1d8)字段的卡片。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1d8)
end
-- ②效果发动条件：对方发动魔法·陷阱卡且自己场上有至少3只表侧「耀圣」怪兽。【真实脚本缺陷 YGO347】第58行误用 Duel.IsChainNegatable(ev) 检查发动能否无效，但卡文与结算均为效果无效（Duel.NegateEffect），应改用 Duel.IsChainDisablable(ev)。
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前连锁是否由对方发动魔法·陷阱卡（EFFECT_TYPE_ACTIVATE）。【真实脚本缺陷 YGO347】此处使用 Duel.IsChainNegatable(ev) 仅校验 EFFECT_CANNOT_INACTIVATE（发动无效），但结算调用 Duel.NegateEffect(ev) 依赖 EFFECT_CANNOT_DISEFFECT（效果无效）。当对方卡免疫效果无效但未免疫发动无效时，本效果会错误允许发动且结算无效失败；当对方卡免疫发动无效但可被效果无效时，又会错误阻止发动。应改用 Duel.IsChainDisablable(ev)。
	return rp==1-tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsChainNegatable(ev)
		-- 检查自己怪兽区域是否存在至少3只表侧表示的「耀圣」怪兽。
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,3,nil)
end
-- ②效果的发动校验及操作信息设置函数：确认同一连锁未发动过①效果，注册本效果的连锁互斥标识，并设置无效效果的操作信息。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家是否未在同一连锁中注册过id标识，以确保①②效果不能在同一连锁上发动。
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
	-- 为当前连锁注册标识id+o（连锁结束重置），用于阻止同一连锁上再发动①效果。
	Duel.RegisterFlagEffect(tp,id+o,RESET_CHAIN,0,1)
	-- 设置操作信息：预计使当前连锁触发卡eg的效果无效（CATEGORY_DISABLE）。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- 过滤函数：筛选表侧表示的同调怪兽。
function s.cdfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO)
end
-- ②效果结算函数：使对方该连锁效果无效；若无效成功、原卡片仍与该连锁关联且可破坏，且自己场上有表侧同调怪兽，则玩家可选择中断处理后将其破坏。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	-- 执行使该连锁效果无效的操作（Duel.NegateEffect），并在无效成功、原卡仍与该连锁关联且可被破坏时进入后续判断。
	if Duel.NegateEffect(ev) and rc:IsRelateToChain(ev) and rc:IsDestructable()
		-- 检查自己怪兽区域是否存在至少1只表侧表示的同调怪兽。
		and Duel.IsExistingMatchingCard(s.cdfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 询问自己玩家是否要执行追加破坏（提示语“是否破坏？”）。
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否破坏？"
		-- 中断当前效果处理，使之后的破坏与前面的无效视为不同时处理。
		Duel.BreakEffect()
		-- 以效果破坏原因（REASON_EFFECT）将那张被无效的卡破坏。
		Duel.Destroy(rc,REASON_EFFECT)
	end
end
