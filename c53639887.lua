--蛇眼神殿スネークアイ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：作为这张卡的发动时的效果处理，可以从自己的手卡·卡组·墓地把1只「蛇眼」怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置。
-- ②：自己场上的炎属性·1星怪兽的攻击力上升1100。
-- ③：1回合1次，对方把怪兽召唤·特殊召唤的场合，以自己·对方场上1张当作永续魔法卡使用的怪兽卡为对象才能发动。那张卡在自己场上特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册场地魔法的发动效果e1（含1回合1张限制）、永续加攻效果e2，以及对方召唤·特招时共享1回合1次触发的e3与e4
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，可以从自己的手卡·卡组·墓地把1只「蛇眼」怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上的炎属性·1星怪兽的攻击力上升1100。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(s.atktg)
	e2:SetValue(1100)
	c:RegisterEffect(e2)
	-- ③：1回合1次，对方把怪兽召唤·特殊召唤的场合，以自己·对方场上1张当作永续魔法卡使用的怪兽卡为对象才能发动。那张卡在自己场上特殊召唤。（与克隆的e4共用单卡1回合1次限制）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1,EFFECT_COUNT_CODE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
end
-- 过滤可放置到魔法与陷阱区域的「蛇眼」怪兽，并检查其原本持有者的魔陷区是否有空位（真缺陷[YGO382]：未检查not c:IsForbidden()）
function s.filter(c,tp)
	-- 判断是否为「蛇眼」怪兽且原本持有者的魔陷区有空位（真缺陷[YGO382]：未排除被禁止令宣言的卡，即缺少not c:IsForbidden()校验）
	return c:IsSetCard(0x19c) and c:IsType(TYPE_MONSTER) and Duel.GetLocationCount(c:GetOwner(),LOCATION_SZONE,tp)>0
end
-- 发动时的效果处理：筛选手卡·卡组·墓地符合条件的「蛇眼」怪兽，询问是否选择1只表侧表示放置到原本持有者的魔陷区并视为永续魔法卡
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 从自己卡组·墓地·手卡获取符合条件且不受王家长眠之谷影响的「蛇眼」怪兽卡片组
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_HAND,0,nil,tp)
	-- 若没有符合条件的怪兽或玩家选择不放置，则直接结束效果处理
	if #g==0 or not Duel.SelectEffectYesNo(tp,c,aux.Stringid(id,1)) then return end  --"是否把「蛇眼」怪兽在场上放置？"
	-- 提示玩家选择要放置到场上的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	local tc=g:Select(tp,1,1,nil):GetFirst()
	-- 将选中的「蛇眼」怪兽表侧表示放置到其原本持有者的魔法与陷阱区域（真缺陷[YGO382]：缺少not c:IsForbidden()校验；经查ocgcore operations.cpp中field::move_to_field默认路径不检STATUS_FORBIDDEN，会导致被禁止令宣言的「蛇眼」怪兽被非法置场，违背官方裁定fid=10758；应在filter中补充and not c:IsForbidden()）
	if Duel.MoveToField(tc,tp,tc:GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
		-- 当作永续魔法卡使用（赋予该卡不可被无效的EFFECT_CHANGE_TYPE变化效果，使其类型变为永续魔法）
		local e1=Effect.CreateEffect(c)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
	end
end
-- 判断是否为自己场上等级1星且属性为炎属性的怪兽
function s.atktg(e,c)
	return c:IsLevel(1) and c:IsAttribute(ATTRIBUTE_FIRE)
end
-- 触发条件检查：判断此次召唤或特殊召唤的怪兽中是否存在由对方玩家进行的召唤
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp)
end
-- 过滤自己或对方场上原本为怪兽、当前当作永续魔法卡使用且可被特殊召唤的卡
function s.sfilter(c,e,tp)
	return c:GetOriginalType()&TYPE_MONSTER>0 and c:GetType()&TYPE_CONTINUOUS+TYPE_SPELL==TYPE_CONTINUOUS+TYPE_SPELL
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的取对象与合法性校验：确认自己主要怪兽区有空位且双方场上存在至少1张当作永续魔法卡使用的怪兽卡
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and s.sfilter(chkc,e,tp) end
	-- 检查阶段确认自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己或对方场上存在至少1张符合条件的永续魔法化怪兽卡可成为对象
		and Duel.IsExistingTarget(s.sfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil,e,tp) end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 以自己或对方场上1张当作永续魔法卡使用的怪兽卡为对象
	local g=Duel.SelectTarget(tp,s.sfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil,e,tp)
	-- 设置当前连锁的特殊召唤操作信息，登记目标卡片与数量1
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果的处理函数：获取对象卡，若仍与效果保持联系则将其特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果发动时选取的对象卡
	local tc=Duel.GetFirstTarget()
	-- 若对象卡仍与本效果保持联系，则将其以表侧表示特殊召唤到自己场上
	if tc:IsRelateToEffect(e) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
end
