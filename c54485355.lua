--昇華騎士－エクスパラディン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤成功的场合才能发动。从手卡·卡组选1只战士族·炎属性怪兽或者二重怪兽当作攻击力上升500的装备卡使用给这张卡装备。
-- ②：有二重怪兽装备的这张卡被对方破坏的场合才能发动。那些装备的二重怪兽从墓地尽可能往自己场上特殊召唤。这个效果特殊召唤的怪兽当作再1次召唤的状态使用。
function c54485355.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤成功的场合才能发动。从手卡·卡组选1只战士族·炎属性怪兽或者二重怪兽当作攻击力上升500的装备卡使用给这张卡装备。（注：第48行 eqop 存在真实参数错位 Bug，见 id 11）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,54485355)
	e1:SetTarget(c54485355.eqtg)
	e1:SetOperation(c54485355.eqop)
	c:RegisterEffect(e1)
	local e2=Effect.Clone(e1)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 辅助永续效果：在离场前的 EVENT_LEAVE_FIELD_P 时点记录当前装备于这张卡的卡片组，供②效果追踪「那些装备的二重怪兽」
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_LEAVE_FIELD_P)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetOperation(c54485355.eqcheck)
	c:RegisterEffect(e4)
	-- ②：有二重怪兽装备的这张卡被对方破坏的场合才能发动。那些装备的二重怪兽从墓地尽可能往自己场上特殊召唤。这个效果特殊召唤的怪兽当作再1次召唤的状态使用。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,54485356)
	e3:SetCondition(c54485355.spcon)
	e3:SetTarget(c54485355.sptg)
	e3:SetOperation(c54485355.spop)
	e3:SetLabelObject(e4)
	c:RegisterEffect(e3)
end
-- ①效果装备过滤函数：筛选二重怪兽或战士族·炎属性怪兽，且满足唯一性限制与未被禁止状态
function c54485355.eqfilter(c,tp)
	return (c:IsType(TYPE_DUAL) or (c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_FIRE))) and c:CheckUniqueOnField(tp) and not c:IsForbidden()
end
-- ①效果发动检测函数：检查魔陷区是否有空位且手卡·卡组存在可装备的符合条件怪兽
function c54485355.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查手卡·卡组是否存在至少1只满足 eqfilter 条件的怪兽
		and Duel.IsExistingMatchingCard(c54485355.eqfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,tp) end
end
-- ①效果处理函数：若自身仍表侧在场关联且魔陷区有空位，从手卡·卡组选1只符合条件的怪兽装备给自身并赋予攻+500（注：第48行 SelectMatchingCard 漏传第8参 nil，存在真实 Bug）
function c54485355.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自己魔陷区已无空位则中断处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 提示玩家选择要装备的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 真实缺陷（LUA106）：Duel.SelectMatchingCard 第8个参数期望为排除对象 ex（Card|Group|nil），第9个参数起才是传给 eqfilter 的额外参数；本行漏写 nil 而把 int 类型的 tp 误放在第8参位置。经核查 ocgcore 源码：libduel.cpp:2720-2725 会静默忽略非 Card/Group 的第8参并令 extraargs=0，导致 eqfilter 收到 tp=nil；libcard.cpp:3397 用 lua_tointeger 将 nil 转为 0；field.cpp:2196-2202 导致玩家1(tp==1)发动时 CheckUniqueOnField(0) 错误检查对方(玩家0)而非自己场上的唯一性限制！应改为 Duel.SelectMatchingCard(tp,c54485355.eqfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,tp)
		local g=Duel.SelectMatchingCard(tp,c54485355.eqfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,tp)
		local tc=g:GetFirst()
		-- 将选出的怪兽当作装备卡装备给这张卡，若装备失败则中断后续效果注册
		if not Duel.Equip(tp,tc,c) then return end
		-- 当作……的装备卡使用给这张卡装备。（注册仅允许装备在升华骑士上的装备对象限制）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetLabelObject(c)
		e1:SetValue(c54485355.eqlimit)
		tc:RegisterEffect(e1)
		-- 当作攻击力上升500的装备卡使用给这张卡装备。（注册装备效果使装备怪兽攻击力上升500）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(500)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
-- 装备对象限制回调函数：仅允许装备在记录的这张升华骑士上
function c54485355.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 离场前检查函数：释放旧卡片组后，记录并 KeepAlive 当前装备在本卡上的卡片组以供②效果使用
function c54485355.eqcheck(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabelObject() then e:GetLabelObject():DeleteGroup() end
	local g=e:GetHandler():GetEquipGroup()
	g:KeepAlive()
	e:SetLabelObject(g)
end
-- ②效果候选过滤函数：筛选当前位于墓地且可特殊召唤的二重怪兽
function c54485355.spfilter(c,e,tp)
	return c:IsType(TYPE_DUAL) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsLocation(LOCATION_GRAVE)
end
-- ②效果发动条件函数：确认是被对方(rp==1-tp)破坏且破坏前位于怪兽区域
function c54485355.spcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and e:GetHandler():IsPreviousLocation(LOCATION_MZONE)
end
-- ②效果发动检测函数：读取离场前记录的装备组，检查怪兽区有空位且其中至少有1只处于墓地可特召的二重怪兽
function c54485355.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=e:GetLabelObject():GetLabelObject()
	-- 检查自己主要怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and g:IsExists(c54485355.spfilter,1,nil,e,tp) end
	local sg=g:Filter(c54485355.spfilter,nil,e,tp)
	-- 将符合条件的墓地二重怪兽设置为广义关联对象以便处理时用 IsRelateToEffect 校验
	Duel.SetTargetCard(sg)
	-- 登记特殊召唤操作信息：预计从墓地特殊召唤对应数量的二重怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,sg,sg:GetCount(),0,0)
end
-- ②效果处理过滤函数：在 spfilter 基础上追加 IsRelateToEffect 校验
function c54485355.spfilter2(c,e,tp)
	return c:IsType(TYPE_DUAL) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsLocation(LOCATION_GRAVE) and c:IsRelateToEffect(e)
end
-- ②效果处理函数：依据当前可用空位（受青眼精灵龙限制时上限为1）从关联的墓地二重怪兽中选出尽可能多的卡分步特殊召唤并启用再度召唤状态
function c54485355.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己主要怪兽区当前可用空格数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	local g=e:GetLabelObject():GetLabelObject()
	-- 从记录的原装备组中按王家长眠之谷规则与 spfilter2 过滤出实际可特召的二重怪兽组
	local sg=g:Filter(aux.NecroValleyFilter(c54485355.spfilter2),nil,e,tp)
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	local spg=sg:Select(tp,ft,ft,nil)
	if spg:GetCount()>0 then
		local tc=spg:GetFirst()
		while tc do
			-- 逐只分步表侧特殊召唤该二重怪兽，若成功则接着调用 EnableDualState() 使其当作再1次召唤状态使用
			if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
				tc:EnableDualState()
			end
			tc=spg:GetNext()
		end
	end
	-- 完成分步特殊召唤结算并触发相应时点
	Duel.SpecialSummonComplete()
end
