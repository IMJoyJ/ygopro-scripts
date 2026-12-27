--天地晦冥
-- 效果：
-- 这个卡名在规则上也当作「忍法」卡使用。
-- ①：自己的「忍者」怪兽给与对方战斗伤害时，以对方场上1张卡为对象才能发动。那张卡破坏。
-- ②：场地区域的表侧表示的这张卡因对方的效果从场上离开，被送去墓地的场合或者被除外的场合，以自己墓地的「忍者」怪兽任意数量为对象才能发动（同名卡最多1张）。那些怪兽里侧守备表示特殊召唤。
local s,id,o=GetID()
-- 初始化卡片「天地晦冥」（规则上也当作「忍法」卡使用，该卡名处理一般在字段/数据库中体现）：注册场地卡发动效果 e0、①己方「忍者」造成战斗伤害时取对象破坏效果 e1、以及②表侧场地卡因对方效果离场送墓（e2）或除外（e3，克隆自 e2）的里侧苏生效果。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- ①：自己的「忍者」怪兽给与对方战斗伤害时，以对方场上1张卡为对象才能发动。那张卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetRange(LOCATION_FZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(s.descon)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- ②：场地区域的表侧表示的这张卡因对方的效果从场上离开，被送去墓地的场合或者被除外的场合，以自己墓地的「忍者」怪兽任意数量为对象才能发动（同名卡最多1张）。那些怪兽里侧守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_REMOVE)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件：检查伤害承受者为对方（ep~=tp），且造成战斗伤害的怪兽属于己方控制并带有「忍者」字段（0x2b）。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp and eg:GetFirst():IsControler(tp) and eg:GetFirst():IsSetCard(0x2b)
end
-- ①效果的取对象与发动检查函数：检查对方场上是否存在任意1张可成为对象的卡，提示并选择1张作为对象，登记破坏操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 检查对方场上（LOCATION_ONFIELD）是否存在至少1张可成为本效果对象的卡，以决定①效果能否发动。
	if chk==0 then return Duel.IsExistingTarget(nil,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向操作玩家发送提示信息，引导选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从对方场上选择1张卡作为①效果的破坏对象。
	local g=Duel.SelectTarget(tp,nil,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 登记当前连锁的破坏操作信息（CATEGORY_DESTROY），目标为所选的1张卡 g。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ①效果的处理函数：获取对象卡，若仍与本效果有联系则将其破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果发动时所选择的对象卡 tc。
	local tc=Duel.GetFirstTarget()
	-- 若对象卡 tc 仍与本效果保持联系，则以效果原因将其破坏。
	if tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end
end
-- ②效果的发动条件：检查本卡是由对方效果（rp==1-tp、REASON_EFFECT）从持有者（控制者为原本持有者）的场地区域以表侧表示离开的。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(c:GetOwner()) and c:IsPreviousLocation(LOCATION_FZONE)
		and c:IsPreviousPosition(POS_FACEUP) and c:IsReason(REASON_EFFECT)
end
-- ②效果的目标过滤函数：检查墓地的卡是否为「忍者」怪兽、可成为效果对象，且能以里侧守备表示特殊召唤到己方场上。
function s.filter(c,e,tp)
	return c:IsSetCard(0x2b) and c:IsCanBeEffectTarget(e)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- ②效果的取对象与发动检查函数：在 chkc 分支验证目标合法性；在 chk==0 分支检查己方怪兽区有空位且墓地存在满足条件的「忍者」怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.filter(chkc,e,tp) end
	-- 检查己方主要/额外怪兽区域是否存在至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且检查自己墓地中是否存在至少1只满足 s.filter 条件且可成为对象的「忍者」怪兽。
		and Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 获取己方怪兽区域当前可用的空格数量 ft，作为本次最多能选择特殊召唤的数量上限。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 向操作玩家发送提示信息，引导选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地满足条件的「忍者」怪兽中，使用 aux.dncheck 保证卡名互不相同，让玩家选择 1 至 ft 只怪兽作为对象。
	local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_GRAVE,0,nil,e,tp):SelectSubGroup(tp,aux.dncheck,false,1,ft)
	-- 将玩家选中的卡组 g 设置为当前连锁的对象。
	Duel.SetTargetCard(g)
	-- 登记当前连锁的特殊召唤操作信息（CATEGORY_SPECIAL_SUMMON），目标为所选卡组 g，数量为 #g。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,#g,0,0)
end
-- ②效果的处理函数：再次检查空位与「青眼精灵龙」限制，筛选仍与本效果有联系的对象怪兽，若超出当前可用空位则由玩家选择保留数量，最后里侧守备表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果处理时己方怪兽区域当前可用的空格数量 ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 获取连锁对象卡片组，并过滤掉已与本效果失去联系的卡片，得到实际可处理的卡组 sg。
	local sg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if #sg>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	if #sg>ft then
		-- 当实际可特召的怪兽数量大于当前空位 ft 时，提示玩家选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		sg=sg:Select(tp,ft,ft,nil)
	end
	-- 将筛选后的怪兽 sg 里侧守备表示特殊召唤到自己场上。【YGO350 误报说明】此处从墓地（公开区域且发动时已取对象）里侧守备表示特殊召唤，双方均已知晓卡片信息，按 OCG 规则与 ygopro 惯例无需调用 Duel.ConfirmCards(1-tp, sg) 向对手再次公开确认。
	Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
end
